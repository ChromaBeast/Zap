import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:zap/shared/state/zap.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_secure_channel.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_socket_frame.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_chunk_cipher.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_helpers.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/streaming_file_digest.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/verified_file_replace.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

part 'lan_direct_transport_service_receive.dart';
part 'lan_direct_transport_service_transfers.dart';
part 'lan_direct_transport_service_transfer_support.dart';
part 'lan_direct_transport_service_receive_io.dart';
part 'lan_direct_transport_service_socket.dart';
part 'lan_direct_transport_service_send.dart';
part 'lan_direct_transport_service_send_retry.dart';
part 'lan_direct_transport_service_send_bytes.dart';
part 'lan_direct_transport_service_send_file.dart';
part 'lan_direct_transport_service_send_bundle.dart';
part 'lan_direct_transport_service_receive_plan.dart';
part 'lan_direct_transport_service_receive_body.dart';
part 'lan_direct_transport_service_receive_bundle.dart';
part 'lan_direct_transport_service_prepare.dart';

/// A batch that has begun must not be sent again on another transport.
class LanDirectTransferStartedException implements Exception {
  const LanDirectTransferStartedException(this.cause);

  final Object cause;

  @override
  String toString() => 'LAN transfer failed after starting: $cause';
}

class LanDirectTransportService extends AppResource {
  LanDirectTransportService({
    DeviceService? deviceService,
    AuthService? authService,
    Future<ServerSocket> Function()? bindServer,
    TransferCancelRouter? cancelRouter,
  })  : _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _authService = authService ?? Zap.find<AuthService>(),
        _bindServer =
            bindServer ?? (() => ServerSocket.bind(InternetAddress.anyIPv4, 0)),
        _cancelRouter = cancelRouter {
    cancelRouter?.register('lan_direct', _cancelRoute);
  }

  /// v2 adds the trailer hash: the sender hashes while it sends and delivers
  /// the digest in a `file_trailer` frame instead of pre-hashing the file.
  /// v3 adds bundles of small files (`bundle_offer`). Resume (`resumeKey` in
  /// an offer) needs no version: older peers ignore the key.
  /// v4 authenticates both ends against the receiver's device key and
  /// encrypts the stream; neither side talks to a peer that does not.
  static const _protocolVersion = 4;

  /// What the hello frame carries as `version`. Receivers older than v2 accept
  /// only an exact 1, so newer senders say 1 and offer more in `maxVersion`.
  static const _helloVersion = 1;
  static const _chunkSize = 1024 * 1024;
  static const maxConcurrentIncoming = 3;

  /// Connections that have not proved the device key yet. A sender opens at
  /// most [_parallelConnections] at once and proves it within milliseconds.
  static const maxUnauthenticatedSockets = 32;
  static const maxUnauthenticatedPerAddress = 8;
  static const _frameTimeout = Duration(seconds: 5);
  static const _maxUnflushedBytes = 8 * 1024 * 1024;
  static const _parallelConnections = 3;
  static const _bundleFileMaxBytes = 1024 * 1024;
  static const _bundleMaxBytes = 16 * 1024 * 1024;
  static const _bundleMaxFiles = 64;
  static const _maxBundleOffer = 256;
  static const _partialMaxAge = Duration(days: 7);

  /// The receiver verifies the whole file before acknowledging it, so the
  /// wait has to grow with size (budgeting a slow 20 MB/s disk) or very large
  /// files are reported failed on the sender after they were saved.
  static Duration resultTimeoutFor(int fileSize) =>
      const Duration(minutes: 5) +
      Duration(seconds: fileSize ~/ (20 * 1024 * 1024));

  final DeviceService _deviceService;
  final AuthService _authService;

  /// Only this account's devices can read it (owner-only device record).
  /// Replaced on every hosting start and when one of the account's devices is
  /// removed, so a key that device remembers stops working.
  Uint8List _localAuthKey = LanDirectAuth.newKey();

  @visibleForTesting
  String get localAuthKey => base64Encode(_localAuthKey);
  final activeTransfers = <ActiveTransfer>[].signal;
  final Map<String, TransferProgressWindowSampler> _progressSamplers = {};
  final Map<String, Socket> _activeSockets = {};
  final Map<String, int> _lastNotificationMs = {};
  final Set<String> _cancelledTransferIds = {};
  final TransferCancelRouter? _cancelRouter;
  late final TransferCanceller _cancelRoute = cancelOwnedTransfer;
  final Queue<Completer<void>> _incomingQueue = Queue<Completer<void>>();
  int _activeIncomingSockets = 0;

  /// Every connection still allowed to deliver files. Sign-out and a key
  /// change take them out, which also stops bytes that were already buffered.
  final Set<Socket> _incomingSockets = {};

  /// The remote address of each connection still proving itself.
  final Map<Socket, String> _unauthenticatedSockets = {};
  Set<String> _knownDeviceIds = const {};
  bool _stalePartialsSwept = false;

  /// Waits before each automatic reconnect after a started batch loses its
  /// connection; its length is the number of retries.
  List<Duration> retryDelays = const [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 8),
  ];

  StreamSubscription<User?>? _authSub;
  StreamSubscription<List<DeviceModel>>? _devicesSub;
  ServerSocket? _server;
  final Future<ServerSocket> Function() _bindServer;
  Future<void>? _hostingStart;
  int? _hostingStartGeneration;
  int _hostingGeneration = 0;

  int? get hostingPort => _server?.port;
  int get protocolVersion => _protocolVersion;

  /// Cancels [transferId] if this transport is still moving it; returns
  /// whether it did. Used by [TransferCancelRouter].
  Future<bool> cancelOwnedTransfer(String transferId) async {
    final live = _find(transferId)?.phase.isTerminal == false;
    if (!live && !_activeSockets.containsKey(transferId)) return false;
    await cancelTransfer(transferId);
    return true;
  }

  Future<void> cancelTransfer(String transferId) async {
    TransportTransferSupport.releaseTransfers(
        activeTransfers.where((item) => item.id == transferId));
    final transfer = _find(transferId);
    if (transfer != null && !transfer.phase.isTerminal) {
      // Remembered so the socket error the destroy below causes ends the
      // card, history and notification as cancelled rather than failed.
      _cancelledTransferIds.add(transferId);
      _putTransfer(transfer.copyWith(
        status: 'Cancelled',
        phase: TransferUiPhase.cancelled,
        detail: AppCopy.text('ui35eb80b5'),
      ));
    }
    final socket = _activeSockets.remove(transferId);
    _lastNotificationMs.remove(transferId);
    if (socket != null) {
      Zap.log(
          'LanDirectTransport: cancelling socket for transferId=$transferId');
      try {
        socket.destroy();
      } catch (e) {
        Zap.log('LanDirectTransport: error destroying socket: $e');
      }
    }
  }

  @override
  void onInit() {
    super.onInit();
    _authSub = _authService.userChanges.listen((user) {
      if (user == null) {
        unawaited(stopHosting());
      } else {
        unawaited(startHosting());
      }
    });
    // The stream does not replay the devices already loaded.
    _knownDeviceIds = {
      for (final device in _deviceService.myDevices) device.id,
    };
    _devicesSub = _deviceService.myDevices.stream.listen(_onDevicesChanged);
    if (_authService.currentUser != null) {
      unawaited(startHosting());
    }
  }

  @override
  void onClose() {
    _cancelRouter?.unregister('lan_direct', _cancelRoute);
    TransportTransferSupport.releaseTransfers(activeTransfers);
    _authSub?.cancel();
    _devicesSub?.cancel();
    _progressSamplers.clear();
    _lastNotificationMs.clear();
    unawaited(stopHosting());
    super.onClose();
  }

  bool canAttemptDevice(DeviceModel device, {required bool sameAccount}) {
    if (!sameAccount) return false;
    if (!_deviceService.isLikelySameLocalNetwork(device)) return false;
    return device.lanDirectEnabled &&
        LanDirectAuth.decodeKey(device.lanDirectKey) != null &&
        (device.lanDirectPort ?? 0) > 0 &&
        (device.ipAddress?.isNotEmpty ?? false);
  }

  Future<void> startHosting() {
    final pending = _hostingStart;
    if (pending != null) {
      if (_hostingStartGeneration != _hostingGeneration) {
        return pending.then((_) => startHosting());
      }
      return pending;
    }
    _hostingStartGeneration = _hostingGeneration;
    return _hostingStart = _startHosting(_hostingGeneration).whenComplete(() {
      _hostingStart = null;
      _hostingStartGeneration = null;
    });
  }

  Future<void> _startHosting(int generation) async {
    if (AppPlatform.isWeb ||
        _server != null ||
        _authService.currentUser == null) {
      return;
    }
    try {
      // Bind first — the socket is what local peers actually need.
      // Network refresh and Firestore update are both independent;
      // fire them unawaited so they don't delay NSD advertising.
      final server = await _bindServer();
      if (generation != _hostingGeneration ||
          _authService.currentUser == null) {
        await server.close();
        return;
      }
      _server = server;
      _localAuthKey = LanDirectAuth.newKey();
      server.listen(_handleIncomingSocket, onError: (Object error) {
        Zap.log('LanDirectTransport: server error: $error');
      });
      unawaited(_deviceService.refreshNetworkContext());
      unawaited(_publishHosting(server.port));
      if (Zap.isRegistered<LanDiscoveryService>()) {
        await Zap.find<LanDiscoveryService>().syncAdvertising(
          port: server.port,
          version: _protocolVersion,
        );
      }
    } catch (error) {
      if (generation != _hostingGeneration) return;
      Zap.log('LanDirectTransport: startHosting failed: $error');
      await _deviceService.clearLanDirectStatus();
      _notifyHostingUnavailableOnce();
    }
  }

  Future<void> _publishHosting(int port) =>
      _deviceService.updateLanDirectStatus(
        enabled: true,
        port: port,
        version: _protocolVersion,
        authKey: localAuthKey,
      );

  /// A removed device can no longer read this one's record, but may remember
  /// its key: replace the key and publish the new one to the remaining ones.
  /// Open connections proved the old key, so any of them could be the removed
  /// device; they all end and the remaining devices connect again.
  void _onDevicesChanged(List<DeviceModel> devices) {
    final ids = {for (final device in devices) device.id};
    final removed = _knownDeviceIds.any((id) => !ids.contains(id));
    _knownDeviceIds = ids;
    final port = hostingPort;
    if (!removed || port == null || _authService.currentUser == null) return;
    _localAuthKey = LanDirectAuth.newKey();
    _endIncomingSockets();
    unawaited(_publishHosting(port).catchError((Object error) {
      Zap.log('LanDirectTransport: publishing a new key failed: $error');
    }));
  }

  void _endIncomingSockets() {
    final sockets = _incomingSockets.toList();
    _incomingSockets.clear();
    for (final socket in sockets) {
      socket.destroy();
    }
  }

  /// One-shot per session: tell the user why peers won't offer direct Wi-Fi
  /// transfers to this device (e.g. port bind blocked by firewall policy).
  static bool _hostingNoticeShown = false;

  void _notifyHostingUnavailableOnce() {
    if (_hostingNoticeShown) return;
    _hostingNoticeShown = true;
    if (!Zap.isRegistered<SystemNoticeService>()) return;
    unawaited(
      Zap.find<SystemNoticeService>().addNotice(
        title: AppCopy.text('ui2db80312'),
        message: AppCopy.text('uif71092f2'),
        type: 'lan_host_unavailable',
        metadata: 'lan_host_unavailable_session',
      ),
    );
  }

  Future<void> stopHosting() async {
    _hostingGeneration++;
    final server = _server;
    _server = null;
    // Admitted for the account that is leaving; nothing more may arrive.
    _endIncomingSockets();
    try {
      await server?.close();
    } catch (_) {}
    if (Zap.isRegistered<LanDiscoveryService>()) {
      await Zap.find<LanDiscoveryService>().stopAdvertising();
    }
    await _deviceService.clearLanDirectStatus();
  }
}
