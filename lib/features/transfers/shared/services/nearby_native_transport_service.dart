import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';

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
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>();

  static const _serviceId = 'com.sheersh.zap.nearby';
  static const Strategy _strategy = Strategy.P2P_CLUSTER;

  final AuthService _authService;
  final DeviceService _deviceService;
  final Nearby _nearby = Nearby();

  final activeTransfers = <ActiveTransfer>[].signal;
  final nearbyPeers = <LocalNearbyPeer>[].signal;

  final Map<String, LocalNearbyPeer> _peerCache = {};
  final Set<String> _connectedEndpoints = <String>{};
  final Map<String, Completer<bool>> _connectionWaiters = {};
  final Map<int, _OutgoingNearbyTransfer> _outgoingTransfers = {};
  final Map<int, _IncomingNearbyMeta> _incomingMetas = {};
  final Map<int, String> _incomingUris = {};
  final Set<int> _incomingCompletedPayloads = <int>{};

  StreamSubscription<User?>? _authSub;
  bool _started = false;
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

  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 2500),
  }) async {
    final existing = _findPeerForDevice(uid: uid, deviceId: deviceId);
    if (existing != null) return existing;
    // Tier-1: give Nearby a short window to surface an already-visible peer.
    // If the peer isn't in range yet, return null immediately so the
    // orchestrator can fall through to the next transport without burning the
    // full 2.5 s timeout (which would stall every non-Nearby send).
    const tier1 = Duration(milliseconds: 300);
    final effectiveDuration = timeout < tier1 ? timeout : tier1;
    try {
      await nearbyPeers.stream
          .firstWhere(
            (peers) => peers.any(
              (peer) => peer.uid == uid && peer.deviceId == deviceId,
            ),
          )
          .timeout(effectiveDuration);
    } catch (_) {}
    return _findPeerForDevice(uid: uid, deviceId: deviceId);
  }

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 2500),
  }) async {
    final existing = _findPeerForUser(uid);
    if (existing != null) return existing;
    try {
      await nearbyPeers.stream
          .firstWhere(
              (peers) => peers.where((peer) => peer.uid == uid).isNotEmpty)
          .timeout(timeout);
    } catch (_) {}
    return _findPeerForUser(uid);
  }

  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    bool silentFailure = false,
  }) async {
    final myUid = _authService.currentUser?.uid;
    if (!isSupportedPlatform || myUid == null) {
      return false;
    }
    if (!await _ensureConnected(peer)) {
      return false;
    }
    var started = false;
    for (var index = 0; index < files.length; index += 1) {
      final file = files[index];
      final filePath = file.path;
      if (filePath == null || filePath.isEmpty) continue;
      // Compute checksum BEFORE starting the payload send so we don't
      // read the disk concurrently with an active Nearby transfer.
      final checksum = await TransferChecksum.sha256ForShareableFile(file);
      final payloadId = await _nearby.sendFilePayload(peer.address, filePath);
      final transferId =
          'nearby_native_${DateTime.now().microsecondsSinceEpoch}_$index';
      _outgoingTransfers[payloadId] = _OutgoingNearbyTransfer(
        transferId: transferId,
        payloadId: payloadId,
        file: file,
        targetLabel: peer.displayName,
      );
      _putTransfer(ActiveTransfer(
        routeLabel: 'Nearby',
        id: transferId,
        fileName: file.name,
        status: 'Sending nearby transferâ¦',
        progress: 0,
        isDownload: false,
        phase: TransferUiPhase.transferring,
        targetLabel: peer.displayName,
        batchIndex: index + 1,
        batchCount: files.length,
        detail: 'Route: Nearby native',
      ));
      started = true;
      await _notifyStart(
        transferId: transferId,
        fileName: file.name,
        isDownload: false,
        detail: 'Route: Nearby native',
      );
      final payloadMeta = jsonEncode({
        'type': 'file_meta',
        'payloadId': payloadId,
        'transferId': transferId,
        'fileName': file.name,
        'relativePath': file.normalizedRelativePath,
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
    if (!started && !silentFailure) {
      Zap.log('NearbyNativeTransport: no readable files to send');
    }
    return started;
  }

  Future<void> cancelTransfer(String transferId) async {
    // 1. Check outgoing transfers
    for (final entry in _outgoingTransfers.entries) {
      if (entry.value.transferId == transferId) {
        final payloadId = entry.key;
        Zap.log('NearbyNativeTransport: cancelling outgoing payloadId=$payloadId');
        try {
          await _nearby.cancelPayload(payloadId);
        } catch (e) {
          Zap.log('NearbyNativeTransport: cancelPayload failed: $e');
        }
        _outgoingTransfers.remove(payloadId);
        return;
      }
    }

    // 2. Check incoming transfers
    for (final entry in _incomingMetas.entries) {
      if (entry.value.transferId == transferId) {
        final payloadId = entry.key;
        Zap.log('NearbyNativeTransport: cancelling incoming payloadId=$payloadId');
        try {
          await _nearby.cancelPayload(payloadId);
        } catch (e) {
          Zap.log('NearbyNativeTransport: cancelPayload failed: $e');
        }
        _incomingMetas.remove(payloadId);
        return;
      }
    }
  }

  bool canAttemptDevice(DeviceModel device) {
    return isSupportedPlatform && _started;
  }
}

