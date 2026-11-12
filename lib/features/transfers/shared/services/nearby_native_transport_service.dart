import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';

part 'nearby_native_transport_service_cancel.dart';
part 'nearby_native_transport_service_connection.dart';
part 'nearby_native_transport_service_payload.dart';
part 'nearby_native_transport_service_peers.dart';
part 'nearby_native_transport_service_incoming_accept.dart';
part 'nearby_native_transport_service_transfer_updates.dart';
part 'nearby_native_transport_service_completion.dart';
part 'nearby_native_transport_service_persistence.dart';
part 'nearby_native_transport_service_models.dart';

class NearbyNativeTransportService extends AppResource {
  NearbyNativeTransportService({
    AuthService? authService,
    DeviceService? deviceService,
    Nearby? nearby,
    TransferCancelRouter? cancelRouter,
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _nearby = nearby ?? Nearby(),
        _cancelRouter = cancelRouter {
    cancelRouter?.register('nearby_native', _cancelRoute);
  }

  final TransferCancelRouter? _cancelRouter;
  late final TransferCanceller _cancelRoute = cancelOwnedTransfer;
  static const _serviceId = 'com.sheersh.zap.nearby';
  static const Strategy _strategy = Strategy.P2P_CLUSTER;

  final AuthService _authService;
  final DeviceService _deviceService;
  final Nearby _nearby;

  final activeTransfers = <ActiveTransfer>[].signal;
  final nearbyPeers = <LocalNearbyPeer>[].signal;

  final Map<String, LocalNearbyPeer> _peerCache = {};
  final Set<String> _connectedEndpoints = <String>{};
  final Map<String, Completer<bool>> _connectionWaiters = {};
  final Map<int, _OutgoingNearbyTransfer> _outgoingTransfers = {};
  final Map<int, _IncomingNearbyMeta> _incomingMetas = {};
  final Map<int, String> _incomingUris = {};
  final Set<int> _incomingCompletedPayloads = <int>{};
  final Set<int> _finalizingPayloads = <int>{};

  StreamSubscription<User?>? _authSub;
  bool _started = false;

  /// Why the last start attempt could not run; [NearbyBlocker.none] when it can.
  NearbyBlocker lastBlocker = NearbyBlocker.none;
  // Guards against concurrent start() invocations racing through
  // _ensurePermissions and issuing duplicate Nearby Connections start calls.
  bool _starting = false;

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
      final endpointName = _endpointNameFor(
        uid: user.uid,
        deviceId: deviceId,
        displayName: user.displayName ?? user.email?.split('@').first ?? 'Zap',
      );
      try {
        await _nearby.stopAdvertising();
        await _nearby.stopDiscovery();
        await _nearby.startAdvertising(
          endpointName,
          _strategy,
          onConnectionInitiated: _onConnectionInitiated,
          onConnectionResult: _onConnectionResult,
          onDisconnected: _onDisconnected,
          serviceId: _serviceId,
        );
        await _nearby.startDiscovery(
          endpointName,
          _strategy,
          onEndpointFound: _onEndpointFound,
          onEndpointLost: _onEndpointLost,
          serviceId: _serviceId,
        );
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
    _peerCache.clear();
    _connectedEndpoints.clear();
    nearbyPeers.clear();
  }

  /// Resolves a discovered peer for [deviceId], waiting up to [timeout].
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

  Future<LocalNearbyPeer?> _waitForPeer(
    LocalNearbyPeer? Function() find,
    Duration timeout,
  ) async {
    final found = Completer<void>();
    // Subscribe before checking, so a peer discovered in between is not missed.
    final subscription = nearbyPeers.stream.listen((_) {
      if (!found.isCompleted && find() != null) found.complete();
    });
    try {
      if (find() == null) {
        await found.future.timeout(timeout, onTimeout: () {});
      }
    } finally {
      await subscription.cancel();
    }
    return find();
  }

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
      var started = false;
      var unreadable = 0;
      for (var index = 0; index < files.length; index += 1) {
        final file = files[index];
        final filePath = file.path;
        if (filePath == null || filePath.isEmpty) {
          unreadable += 1;
          continue;
        }
        // Compute checksum BEFORE starting the payload send so we don't
        // read the disk concurrently with an active Nearby transfer.
        final checksum = await TransferChecksum.sha256ForShareableFile(file);
        // Submission may send bytes even if the platform call later throws.
        attempt.payloadAttempted();
        final payloadId = await _nearby.sendFilePayload(peer.address, filePath);
        final transferId =
            'nearby_native_${DateTime.now().microsecondsSinceEpoch}_$index';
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
          batchIndex: index + 1,
          batchCount: files.length,
          detail: AppCopy.text('ui9dadb872'),
        ));
        started = true;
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
          'sha256': checksum,
          'senderUid': myUid,
          'senderDeviceId': _deviceService.currentDeviceId,
        });
        await _nearby.sendBytesPayload(
          peer.address,
          utf8.encode(payloadMeta),
        );
      }
      if (started && unreadable > 0) {
        AppToast.error(
          'Some files were not sent',
          detail: '$unreadable file(s) could not be read from this device.',
        );
      }
      if (!started && !silentFailure) {
        Zap.log('NearbyNativeTransport: no readable files to send');
      }
      return started;
    } catch (error) {
      throw NearbySendFailure(attempt.failure(error));
    }
  }
}
