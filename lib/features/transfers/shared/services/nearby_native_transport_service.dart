import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'dart:convert';
import 'dart:io';
import 'dart:math' show Random, max;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_file_copier.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_strategy.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_presence_limits.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/widgets/dialogs/nearby_code_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';

part 'nearby_native_transport_service_cancel.dart';
part 'nearby_native_transport_service_exclusive.dart';
part 'nearby_native_transport_service_connection.dart';
part 'nearby_native_transport_service_payload.dart';
part 'nearby_native_transport_service_peers.dart';
part 'nearby_native_transport_service_incoming_accept.dart';
part 'nearby_native_transport_service_incoming_offers.dart';
part 'nearby_native_transport_service_incoming_drop.dart';
part 'nearby_native_transport_service_outgoing_offers.dart';
part 'nearby_native_transport_service_transfer_updates.dart';
part 'nearby_native_transport_service_completion.dart';
part 'nearby_native_transport_service_persistence.dart';
part 'nearby_native_transport_service_models.dart';
part 'nearby_native_transport_service_digest.dart';

class NearbyNativeTransportService extends AppResource {
  NearbyNativeTransportService({
    AuthService? authService,
    DeviceService? deviceService,
    Nearby? nearby,
    TransferCancelRouter? cancelRouter,
    Strategy? strategy,
    NearbyPermissions? permissions,
    NearbyNativeFileCopier? fileCopier,
    NearbyNativeTimings timings = const NearbyNativeTimings(),
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _nearby = nearby ?? Nearby(),
        _strategy = strategy ?? resolveNearbyStrategy(),
        _permissions = permissions ?? const NearbyPermissions(),
        _injectedCopier = fileCopier,
        _timings = timings,
        _cancelRouter = cancelRouter {
    cancelRouter?.register('nearby_native', _cancelRoute);
  }

  final TransferCancelRouter? _cancelRouter;
  late final TransferCanceller _cancelRoute = cancelOwnedTransfer;
  static const _serviceId = 'com.sheersh.zap.nearby';

  /// Defaults to P2P_CLUSTER; only debug/profile builds can override it.
  final Strategy _strategy;
  final NearbyPermissions _permissions;
  final _radio = _NearbyRadioState();

  final AuthService _authService;
  final DeviceService _deviceService;
  final Nearby _nearby;
  final NearbyNativeFileCopier? _injectedCopier;
  late final _fileCopier =
      _injectedCopier ?? NearbyNativeFileCopier(nearby: _nearby);
  final NearbyNativeTimings _timings;
  final _digest = _NearbyDigestState();

  final activeTransfers = <ActiveTransfer>[].signal;
  final nearbyPeers = <LocalNearbyPeer>[].signal;

  final Map<String, LocalNearbyPeer> _peerCache = {};
  final Set<String> _connectedEndpoints = <String>{};
  final Map<String, Completer<bool>> _connectionWaiters = {};
  final Map<int, _OutgoingNearbyTransfer> _outgoingTransfers = {};
  final Map<int, _IncomingNearbyMeta> _incomingMetas = {};
  final Map<int, _IncomingNearbyFile> _incomingFiles = {};
  final Set<int> _finalizingPayloads = <int>{};
  final _offers = _NearbyOfferState();

  StreamSubscription<User?>? _authSub;
  bool _started = false;

  /// Why the last start attempt could not run; [NearbyBlocker.none] when it can.
  NearbyBlocker lastBlocker = NearbyBlocker.none;
  // Guards against concurrent start() invocations racing through
  // _ensurePermissions and issuing duplicate Nearby Connections start calls.
  bool _starting = false;
  bool _prompted = false;

  bool get isSupportedPlatform => Platform.isAndroid;
  bool get isAvailable => isSupportedPlatform && _started;

  @override
  void onInit() {
    super.onInit();
    _authSub = _authService.userChanges.listen((user) async {
      if (user == null) {
        await stop();
        return;
      }
      await start();
    });
    if (_authService.currentUser != null) {
      unawaited(start());
    }
  }

  @override
  void onClose() {
    _cancelRouter?.unregister('nearby_native', _cancelRoute);
    TransportTransferSupport.releaseTransfers(activeTransfers);
    _authSub?.cancel();
    unawaited(stop());
    super.onClose();
  }

  Future<void> start() async {
    if (!isSupportedPlatform || _started || _starting) return;
    _starting = true;
    try {
      final user = _authService.currentUser;
      final deviceId = _deviceService.currentDeviceId;
      if (user == null || deviceId == null || deviceId.isEmpty) return;
      if (!await _ensurePermissions()) return;
      _radio.tag = null;
      final endpointName = _endpointNameFor(
        displayName: user.displayName,
      );
      try {
        await _startRadios(endpointName);
        _started = true;
      } catch (error) {
        _started = false;
        Zap.log('NearbyNativeTransport: start failed: $error');
      }
    } finally {
      _starting = false;
    }
  }

  Future<void> stop() async {
    _started = false;
    try {
      await _nearby.stopAllEndpoints();
    } catch (_) {}
    try {
      await _nearby.stopAdvertising();
    } catch (_) {}
    try {
      await _nearby.stopDiscovery();
    } catch (_) {}
    _dropAllIncoming();
    _connectedEndpoints.toList().forEach(_forgetLink);
    _offers.linkCodes.clear();
    _peerCache.clear();
    _connectedEndpoints.clear();
    _radio.payloadClocks.clear();
    nearbyPeers.clear();
  }

  /// Resolves a discovered peer that claims [deviceId], waiting up to
  /// [timeout]. The claim is unproven: never send to the result unasked.
  /// Without an explicit [timeout] this only peeks briefly (300 ms), so a
  /// send to a peer that is not in range falls through to the next transport
  /// without stalling.
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration? timeout,
  }) {
    return _waitForPeer(
      () => _findPeerForDevice(uid: uid, deviceId: deviceId),
      timeout ?? const Duration(milliseconds: 300),
    );
  }

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 2500),
  }) {
    return _waitForPeer(() => _findPeerForUser(uid), timeout);
  }

  Future<void> _sendNativeFile(
    LocalNearbyPeer peer,
    _PlannedNearbyFile planned, {
    required int total,
    required bool deferHash,
    required String myUid,
    required NearbySendAttempt attempt,
  }) async {
    final file = planned.file;
    final transferId = planned.transferId;
    // Peers that take a deferred checksum get it after the payload has
    // started; older peers still need it in file_meta, so hash first.
    final checksum =
        deferHash ? null : await TransferChecksum.sha256ForShareableFile(file);
    // Submission may send bytes even if the platform call later throws.
    attempt.payloadAttempted();
    final payloadId = await _nearby.sendFilePayload(peer.address, planned.path);
    _outgoingTransfers[payloadId] = _OutgoingNearbyTransfer(
      transferId: transferId,
      payloadId: payloadId,
      file: file,
      targetLabel: peer.displayName,
      endpointId: peer.address,
    );
    TransportTransferSupport.stageContent(transferId, file.contentKind);
    _putTransfer(ActiveTransfer(
      routeLabel: 'Nearby',
      id: transferId,
      fileName: file.name,
      status: 'Sending nearby transfer…',
      progress: 0,
      isDownload: false,
      phase: TransferUiPhase.transferring,
      targetLabel: peer.displayName,
      batchIndex: planned.index + 1,
      batchCount: total,
      detail: AppCopy.text('ui9dadb872'),
    ));
    await _notifyStart(
      transferId: transferId,
      fileName: file.name,
      isDownload: false,
      detail: AppCopy.text('ui9dadb872'),
    );
    final payloadMeta = jsonEncode({
      'type': 'file_meta',
      'payloadId': payloadId,
      'transferId': transferId,
      'fileName': file.name,
      'relativePath': file.normalizedRelativePath,
      if (file.contentKind != ShareContentKind.file)
        'contentKind': file.contentKind.name,
      'size': file.size,
      if (deferHash) 'hash': NearbyNativeProtocol.deferredHash,
      if (!deferHash) 'sha256': checksum,
      'senderUid': myUid,
      'senderDeviceId': _deviceService.currentDeviceId,
    });
    await _nearby.sendBytesPayload(
      peer.address,
      utf8.encode(payloadMeta),
    );
    if (deferHash) _queueDigest(peer.address, payloadId, file);
  }

  /// Connects to [peer] and sends [files] once the sender has confirmed the
  /// link's code and the receiver has accepted them. The peer's uid and name
  /// are only claims, so the confirmation is never skipped.
  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    bool silentFailure = false,
  }) async {
    final attempt = NearbySendAttempt();
    try {
      final myUid = _authService.currentUser?.uid;
      if (!isSupportedPlatform || myUid == null) {
        return false;
      }
      if (!await _ensureConnected(peer)) {
        return false;
      }
      final planned = _planFiles(files);
      if (planned.isEmpty) {
        if (!silentFailure) {
          Zap.log('NearbyNativeTransport: no readable files to send');
        }
        return false;
      }
      final accepted = await _clearToSend(peer, planned, myUid: myUid);
      attempt.receiverAccepted();
      final deferHash = (await _peerCapabilities(peer.address))
          .contains(NearbyNativeProtocol.deferredHashCap);
      for (final file in planned) {
        if (!accepted.contains(file.transferId)) {
          await _recordSkippedByReceiver(peer, file);
          continue;
        }
        await _sendNativeFile(
          peer,
          file,
          total: files.length,
          deferHash: deferHash,
          myUid: myUid,
          attempt: attempt,
        );
      }
      final unreadable = files.length - planned.length;
      if (unreadable > 0) {
        AppToast.error(
          'Some files were not sent',
          detail: '$unreadable file(s) could not be read from this device.',
        );
      }
      return true;
    } on NearbySendFailure {
      rethrow;
    } catch (error) {
      throw NearbySendFailure(attempt.failure(error));
    }
  }
}
