import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' as d;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:path/path.dart' as p;
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class NearbyNativeTransportService extends GetxService {
  NearbyNativeTransportService({
    AuthService? authService,
    DeviceService? deviceService,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>();

  static const _serviceId = 'com.sheersh.zap.nearby';
  static const Strategy _strategy = Strategy.P2P_CLUSTER;

  final AuthService _authService;
  final DeviceService _deviceService;
  final Nearby _nearby = Nearby();

  final activeTransfers = <ActiveTransfer>[].obs;
  final nearbyPeers = <LocalNearbyPeer>[].obs;

  final Map<String, LocalNearbyPeer> _peerCache = {};
  final Set<String> _connectedEndpoints = <String>{};
  final Map<String, Completer<bool>> _connectionWaiters = {};
  final Map<int, _OutgoingNearbyTransfer> _outgoingTransfers = {};
  final Map<int, _IncomingNearbyMeta> _incomingMetas = {};
  final Map<int, String> _incomingUris = {};
  final Set<int> _incomingCompletedPayloads = <int>{};

  StreamSubscription<User?>? _authSub;
  bool _started = false;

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
    if (!isSupportedPlatform || _started) return;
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
      Get.log('NearbyNativeTransport: start failed: $error');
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
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    final existing = _findPeerForDevice(uid: uid, deviceId: deviceId);
    if (existing != null) return existing;
    try {
      await nearbyPeers.stream
          .firstWhere(
            (peers) => peers.any(
              (peer) => peer.uid == uid && peer.deviceId == deviceId,
            ),
          )
          .timeout(timeout);
    } catch (_) {}
    return _findPeerForDevice(uid: uid, deviceId: deviceId);
  }

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1200),
  }) async {
    final existing = _findPeerForUser(uid);
    if (existing != null) return existing;
    try {
      await nearbyPeers.stream
          .firstWhere((peers) => peers.where((peer) => peer.uid == uid).isNotEmpty)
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
      final payloadId = await _nearby.sendFilePayload(peer.address, filePath);
      final transferId = 'nearby_native_${DateTime.now().microsecondsSinceEpoch}_$index';
      final checksum = await TransferChecksum.sha256ForShareableFile(file);
      _outgoingTransfers[payloadId] = _OutgoingNearbyTransfer(
        transferId: transferId,
        payloadId: payloadId,
        file: file,
        targetLabel: peer.displayName,
      );
      _putTransfer(ActiveTransfer(
        id: transferId,
        fileName: file.name,
        status: 'Sending nearby transfer...',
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
      Get.log('NearbyNativeTransport: no readable files to send');
    }
    return started;
  }

  bool canAttemptDevice(DeviceModel device) {
    return isSupportedPlatform && _started;
  }

  void _onEndpointFound(String id, String endpointName, String serviceId) {
    final peer = _peerFromEndpoint(id, endpointName);
    if (peer == null) {
      return;
    }
    _peerCache[id] = peer;
    _refreshPeers();
  }

  void _onEndpointLost(String? id) {
    if (id == null || id.isEmpty) return;
    _peerCache.remove(id);
    _connectedEndpoints.remove(id);
    _refreshPeers();
  }

  void _onConnectionInitiated(String id, ConnectionInfo info) {
    _peerCache[id] ??= LocalNearbyPeer(
      uid: '',
      displayName: 'Nearby Device',
      deviceId: '',
      publicKey: 'nearby-native',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: id,
      port: 0,
      visibility: 'nearby',
    );
    _nearby.acceptConnection(
      id,
      onPayLoadRecieved: _onPayloadReceived,
      onPayloadTransferUpdate: _onPayloadTransferUpdate,
    );
  }

  void _onConnectionResult(String id, Status status) {
    if (status == Status.CONNECTED) {
      _connectedEndpoints.add(id);
      _connectionWaiters.remove(id)?.complete(true);
      return;
    }
    _connectedEndpoints.remove(id);
    _connectionWaiters.remove(id)?.complete(false);
  }

  void _onDisconnected(String id) {
    _connectedEndpoints.remove(id);
  }

  void _onPayloadReceived(String endpointId, Payload payload) {
    if (payload.type == PayloadType.FILE) {
      if (payload.uri != null) {
        _incomingUris[payload.id] = payload.uri!;
      }
      unawaited(_tryFinalizeIncoming(payload.id));
      return;
    }
    if (payload.type != PayloadType.BYTES || payload.bytes == null) return;
    final decoded = utf8.decode(payload.bytes!);
    Map<String, dynamic> message;
    try {
      message = jsonDecode(decoded) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final type = message['type'] as String?;
    if (type == 'file_meta') {
      final payloadId = (message['payloadId'] as num?)?.toInt();
      if (payloadId == null) return;
      _incomingMetas[payloadId] = _IncomingNearbyMeta(
        payloadId: payloadId,
        transferId: message['transferId'] as String? ?? const Uuid().v4(),
        fileName: message['fileName'] as String? ?? 'Incoming file',
        relativePath: message['relativePath'] as String?,
        size: (message['size'] as num?)?.toInt() ?? 0,
        sha256: message['sha256'] as String?,
        senderUid: message['senderUid'] as String?,
        senderDeviceId: message['senderDeviceId'] as String?,
        endpointId: endpointId,
      );
      unawaited(_tryFinalizeIncoming(payloadId));
      return;
    }
    if (type == 'file_result') {
      final payloadId = (message['payloadId'] as num?)?.toInt();
      if (payloadId == null) return;
      final outgoing = _outgoingTransfers.remove(payloadId);
      if (outgoing == null) return;
      final status = message['status'] as String? ?? 'failed';
      final detail = message['detail'] as String? ??
          (status == 'completed'
              ? 'Saved on recipient device.'
              : 'Nearby native transfer failed.');
      if (status == 'completed' || status == 'skipped') {
        unawaited(_completeOutgoing(
          outgoing,
          status: status,
          detail: detail,
        ));
      } else {
        unawaited(_failOutgoing(outgoing, detail));
      }
    }
  }

  void _onPayloadTransferUpdate(String endpointId, PayloadTransferUpdate update) {
    final outgoing = _outgoingTransfers[update.id];
    if (outgoing != null) {
      if (update.status == PayloadStatus.IN_PROGRESS) {
        unawaited(_updateTransferProgress(
          transferId: outgoing.transferId,
          fileName: outgoing.file.name,
          isDownload: false,
          bytesDone: update.bytesTransferred,
          totalBytes: update.totalBytes,
        ));
      } else if (update.status == PayloadStatus.FAILURE) {
        _outgoingTransfers.remove(update.id);
        unawaited(_failOutgoing(outgoing, 'Nearby native transfer failed.'));
      }
    }

    final incoming = _incomingMetas[update.id];
    if (incoming != null && update.status == PayloadStatus.IN_PROGRESS) {
      unawaited(_updateTransferProgress(
        transferId: incoming.transferId,
        fileName: incoming.fileName,
        isDownload: true,
        bytesDone: update.bytesTransferred,
        totalBytes: update.totalBytes,
      ));
    }
    if (update.status == PayloadStatus.SUCCESS) {
      _incomingCompletedPayloads.add(update.id);
      unawaited(_tryFinalizeIncoming(update.id));
    }
  }

  Future<void> _tryFinalizeIncoming(int payloadId) async {
    final meta = _incomingMetas[payloadId];
    final uri = _incomingUris[payloadId];
    if (meta == null || uri == null || !_incomingCompletedPayloads.contains(payloadId)) {
      return;
    }
    final receivePrefs = Get.find<ReceivePreferencesService>();
    final accepted = await _acceptIncomingTransfer(
      meta,
      receivePrefs: receivePrefs,
    );
    if (accepted == null) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'failed',
        detail: 'Recipient rejected the nearby native transfer.',
      );
      await _discardIncomingUri(uri);
      _incomingMetas.remove(payloadId);
      _incomingUris.remove(payloadId);
      _incomingCompletedPayloads.remove(payloadId);
      return;
    }

    final resolved = await _resolveIncomingPath(
      destinationDirectory: accepted.destinationDirectory,
      duplicatePolicy: accepted.duplicatePolicy,
      fileName: meta.fileName,
      relativePath: meta.relativePath,
    );
    if (resolved.skipped) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'skipped',
        detail: 'Skipped because the file already exists.',
      );
      await _discardIncomingUri(uri);
      await _completeIncoming(meta, resolved.finalPath, status: 'skipped');
      return;
    }

    _putTransfer(ActiveTransfer(
      id: meta.transferId,
      fileName: meta.fileName,
      status: 'Receiving nearby transfer...',
      progress: 0.99,
      isDownload: true,
      phase: TransferUiPhase.transferring,
      detail: 'Route: Nearby native',
    ));
    await _notifyStart(
      transferId: meta.transferId,
      fileName: meta.fileName,
      isDownload: true,
      detail: 'Route: Nearby native',
    );
    try {
      await Directory(p.dirname(resolved.finalPath)).create(recursive: true);
      await _nearby.copyFileAndDeleteOriginal(uri, resolved.finalPath);
      if (meta.sha256 != null && meta.sha256!.isNotEmpty) {
        final actual = await TransferChecksum.sha256ForFilePath(resolved.finalPath);
        if (actual != meta.sha256) {
          if (await File(resolved.finalPath).exists()) {
            await File(resolved.finalPath).delete();
          }
          throw StateError('Checksum verification failed after saving.');
        }
      }
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'completed',
        detail: 'Saved on this device over nearby native.',
      );
      await _completeIncoming(meta, resolved.finalPath, status: 'completed');
      if (receivePrefs.autoOpenOnReceive) {
        await HistoryFileActionsService().openPath(resolved.finalPath);
      }
    } catch (error) {
      await _sendResult(
        meta.endpointId,
        payloadId,
        status: 'failed',
        detail: error.toString(),
      );
      await _failIncoming(meta, error.toString());
      await _discardIncomingUri(uri);
    } finally {
      _incomingMetas.remove(payloadId);
      _incomingUris.remove(payloadId);
      _incomingCompletedPayloads.remove(payloadId);
    }
  }

  Future<bool> _ensureConnected(LocalNearbyPeer peer) async {
    if (_connectedEndpoints.contains(peer.address)) {
      return true;
    }
    final waiter = _connectionWaiters[peer.address] ??= Completer<bool>();
    if (!waiter.isCompleted) {
      try {
        await _nearby.requestConnection(
          _endpointNameFor(
            uid: _authService.currentUser!.uid,
            deviceId: _deviceService.currentDeviceId ?? 'unknown',
            displayName: _authService.currentUser!.displayName ??
                _authService.currentUser!.email?.split('@').first ??
                'Zap',
          ),
          peer.address,
          onConnectionInitiated: _onConnectionInitiated,
          onConnectionResult: _onConnectionResult,
          onDisconnected: _onDisconnected,
        );
      } catch (error) {
        _connectionWaiters.remove(peer.address);
        Get.log('NearbyNativeTransport: requestConnection failed: $error');
        return false;
      }
    }
    try {
      return await waiter.future.timeout(const Duration(seconds: 6));
    } catch (_) {
      _connectionWaiters.remove(peer.address);
      return false;
    }
  }

  Future<bool> _ensurePermissions() async {
    if (!Platform.isAndroid) return false;
    final locationGranted = await Permission.locationWhenInUse.request();
    final bluetoothResults = await <Permission>[
      Permission.bluetooth,
      Permission.bluetoothAdvertise,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
    ].request();
    final nearbyWifi = await Permission.nearbyWifiDevices.request();
    final locationEnabled = await Permission.location.serviceStatus.isEnabled;
    final bluetoothEnabled = await Permission.bluetooth.serviceStatus.isEnabled;
    return locationGranted.isGranted &&
        bluetoothResults.values.every((status) => status.isGranted) &&
        nearbyWifi.isGranted &&
        locationEnabled &&
        bluetoothEnabled;
  }

  LocalNearbyPeer? _findPeerForDevice({
    required String uid,
    required String deviceId,
  }) {
    for (final peer in _peerCache.values) {
      if (peer.uid == uid && peer.deviceId == deviceId) {
        return peer;
      }
    }
    return null;
  }

  LocalNearbyPeer? _findPeerForUser(String uid) {
    for (final peer in _peerCache.values) {
      if (peer.uid == uid) {
        return peer;
      }
    }
    return null;
  }

  LocalNearbyPeer? _peerFromEndpoint(String endpointId, String endpointName) {
    final parts = endpointName.split('|');
    if (parts.length < 3) return null;
    return LocalNearbyPeer(
      uid: parts[0],
      deviceId: parts[1],
      displayName: parts.sublist(2).join('|'),
      publicKey: 'nearby-native',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: endpointId,
      port: 0,
      visibility: 'nearby',
    );
  }

  String _endpointNameFor({
    required String uid,
    required String deviceId,
    required String displayName,
  }) {
    final safeName = displayName.replaceAll('|', '/').trim();
    return '$uid|$deviceId|${safeName.isEmpty ? 'Zap' : safeName}';
  }

  void _refreshPeers() {
    nearbyPeers.assignAll(_peerCache.values.toList(growable: false));
  }

  Future<_AcceptedIncomingNearbyTransfer?> _acceptIncomingTransfer(
    _IncomingNearbyMeta meta, {
    required ReceivePreferencesService receivePrefs,
  }) async {
    final myUid = _authService.currentUser?.uid;
    final senderUid = meta.senderUid;
    final senderLabel = _peerCache[meta.endpointId]?.displayName ??
        meta.senderDeviceId ??
        'Nearby Device';
    final storageHealth = Get.find<StorageHealthService>();
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: meta.size,
    );
    final isSameAccount =
        senderUid != null && myUid != null && senderUid == myUid;
    final autoAcceptTrusted =
        !isSameAccount && receivePrefs.shouldAutoAcceptFriend(senderUid);

    if ((isSameAccount &&
            receivePrefs.autoAcceptSameAccount &&
            initialHealth.writable &&
            initialHealth.enoughSpace) ||
        (autoAcceptTrusted &&
            initialHealth.writable &&
            initialHealth.enoughSpace)) {
      receivePrefs.setPendingPlan(
        PendingReceivePlan(
          destinationDirectory: initialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          files: [
            ReceiveFilePlan(
              fileName: meta.fileName,
              size: meta.size,
              transferId: meta.transferId,
              relativePath: meta.relativePath,
              sha256: meta.sha256,
            ),
          ],
        ),
      );
      return _AcceptedIncomingNearbyTransfer(
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
      );
    }

    final decision = await TransferAcceptDialog.show(
      titleText: 'Incoming Nearby File',
      senderLabel: senderLabel,
      summaryName: meta.fileName,
      sizeLabel: '${(meta.size / (1024 * 1024)).toStringAsFixed(2)} MB',
      fileOptions: [
        TransferAcceptFileOption(
          id: meta.transferId,
          name: meta.fileName,
          size: meta.size,
          relativePath: meta.relativePath,
          sha256: meta.sha256,
        ),
      ],
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
      rememberSenderLabel: isSameAccount || senderUid == null
          ? null
          : 'Always auto-accept from this sender',
    );
    if (decision == null ||
        !decision.acceptedFileIds.contains(meta.transferId)) {
      return null;
    }

    final finalHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded: meta.size,
    );
    if (!finalHealth.writable || !finalHealth.enoughSpace) {
      AppToast.error(
        'Not enough storage',
        detail: finalHealth.errorMessage ??
            'Choose another folder and try again.',
      );
      return _acceptIncomingTransfer(meta, receivePrefs: receivePrefs);
    }

    if (!isSameAccount &&
        senderUid != null &&
        senderUid.trim().isNotEmpty &&
        decision.rememberSenderTrust) {
      receivePrefs.setFriendAutoAccept(senderUid, true);
    }

    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: decision.destinationDirectory,
        duplicatePolicy: decision.duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: meta.fileName,
            size: meta.size,
            transferId: meta.transferId,
            relativePath: meta.relativePath,
            sha256: meta.sha256,
          ),
        ],
      ),
    );
    return _AcceptedIncomingNearbyTransfer(
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
    );
  }

  Future<void> _updateTransferProgress({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required int bytesDone,
    required int totalBytes,
  }) async {
    final progress = totalBytes <= 0 ? 0.0 : bytesDone / totalBytes;
    _putTransfer(
      (_findTransfer(transferId) ??
              ActiveTransfer(
                id: transferId,
                fileName: fileName,
                status: isDownload
                    ? 'Receiving nearby transfer...'
                    : 'Sending nearby transfer...',
                progress: progress,
                isDownload: isDownload,
                phase: TransferUiPhase.transferring,
              ))
          .copyWith(
        status: isDownload
            ? 'Receiving nearby transfer...'
            : 'Sending nearby transfer...',
        progress: progress.clamp(0.0, 1.0),
        phase: TransferUiPhase.transferring,
        detail: 'Route: Nearby native',
      ),
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().updateTransferProgressNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        progress: progress.clamp(0.0, 0.99),
        detail: 'Route: Nearby native',
      );
    }
  }

  Future<void> _notifyStart({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String detail,
  }) async {
    if (!Get.isRegistered<NotificationService>()) return;
    await Get.find<NotificationService>().showTransferStartedNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status:
          isDownload ? 'Receiving nearby transfer...' : 'Sending nearby transfer...',
      detail: detail,
    );
  }

  Future<void> _completeOutgoing(
    _OutgoingNearbyTransfer outgoing, {
    required String status,
    required String detail,
  }) async {
    _putTransfer(_findTransfer(outgoing.transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: outgoing.transferId,
      fileName: outgoing.file.name,
      fileSize: outgoing.file.size,
      userOrDeviceName: outgoing.targetLabel,
      isSender: true,
      status: status,
      filePath: outgoing.file.path,
    );
    if (Get.isRegistered<NotificationService>()) {
      if (status == 'completed') {
        await Get.find<NotificationService>().completeTransferNotification(
          transferId: outgoing.transferId,
          fileName: outgoing.file.name,
          isDownload: false,
          detail: detail,
        );
      } else {
        await Get.find<NotificationService>().skipTransferNotification(
          transferId: outgoing.transferId,
          fileName: outgoing.file.name,
          isDownload: false,
          detail: detail,
        );
      }
    }
  }

  Future<void> _failOutgoing(
    _OutgoingNearbyTransfer outgoing,
    String detail,
  ) async {
    _putTransfer(_findTransfer(outgoing.transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: outgoing.transferId,
      fileName: outgoing.file.name,
      fileSize: outgoing.file.size,
      userOrDeviceName: outgoing.targetLabel,
      isSender: true,
      status: 'failed',
      filePath: outgoing.file.path,
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().failTransferNotification(
        transferId: outgoing.transferId,
        fileName: outgoing.file.name,
        isDownload: false,
        status: 'Nearby native transfer failed',
        detail: detail,
      );
    }
  }

  Future<void> _completeIncoming(
    _IncomingNearbyMeta meta,
    String savedPath, {
    required String status,
  }) async {
    _putTransfer((_findTransfer(meta.transferId) ??
            ActiveTransfer(
              id: meta.transferId,
              fileName: meta.fileName,
              status: 'Completed',
              progress: 1,
              isDownload: true,
            ))
        .copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: status == 'completed'
          ? 'Saved on this device over nearby native.'
          : 'Skipped because the file already exists.',
    ));
    await _writeHistory(
      transferId: meta.transferId,
      fileName: meta.fileName,
      fileSize: meta.size,
      userOrDeviceName: meta.senderDeviceId ?? 'My Device',
      isSender: false,
      status: status,
      filePath: savedPath,
    );
    if (Get.isRegistered<NotificationService>()) {
      if (status == 'completed') {
        await Get.find<NotificationService>().completeTransferNotification(
          transferId: meta.transferId,
          fileName: meta.fileName,
          isDownload: true,
          detail: savedPath,
        );
      } else {
        await Get.find<NotificationService>().skipTransferNotification(
          transferId: meta.transferId,
          fileName: meta.fileName,
          isDownload: true,
          detail: savedPath,
        );
      }
    }
  }

  Future<void> _failIncoming(_IncomingNearbyMeta meta, String detail) async {
    _putTransfer((_findTransfer(meta.transferId) ??
            ActiveTransfer(
              id: meta.transferId,
              fileName: meta.fileName,
              status: 'Failed',
              progress: 0,
              isDownload: true,
            ))
        .copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: meta.transferId,
      fileName: meta.fileName,
      fileSize: meta.size,
      userOrDeviceName: meta.senderDeviceId ?? 'My Device',
      isSender: false,
      status: 'failed',
    );
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().failTransferNotification(
        transferId: meta.transferId,
        fileName: meta.fileName,
        isDownload: true,
        status: 'Could not save on this device',
        detail: detail,
      );
    }
  }

  Future<void> _sendResult(
    String endpointId,
    int payloadId, {
    required String status,
    required String detail,
  }) async {
    await _nearby.sendBytesPayload(
      endpointId,
      utf8.encode(jsonEncode({
        'type': 'file_result',
        'payloadId': payloadId,
        'status': status,
        'detail': detail,
      })),
    );
  }

  Future<void> _discardIncomingUri(String uri) async {
    try {
      final file = File(uri);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }

  Future<_ResolvedIncomingPath> _resolveIncomingPath({
    required String destinationDirectory,
    required DuplicateNamePolicy duplicatePolicy,
    required String fileName,
    required String? relativePath,
  }) async {
    final parts = p.posix
        .split(relativePath ?? '')
        .map(TransferStringUtils.sanitizeFilename)
        .where((part) => part.isNotEmpty && part != '.' && part != '..')
        .toList(growable: false);
    final safeRelative =
        parts.isEmpty ? TransferStringUtils.sanitizeFilename(fileName) : p.joinAll(parts);
    final basePath =
        p.join(destinationDirectory, p.joinAll(p.posix.split(safeRelative)));
    final baseFile = File(basePath);
    if (!await baseFile.exists()) {
      return _ResolvedIncomingPath(finalPath: basePath);
    }
    if (duplicatePolicy == DuplicateNamePolicy.skip) {
      return _ResolvedIncomingPath(finalPath: basePath, skipped: true);
    }
    if (duplicatePolicy == DuplicateNamePolicy.replace) {
      if (await baseFile.exists()) {
        await baseFile.delete();
      }
      return _ResolvedIncomingPath(finalPath: basePath);
    }
    final dir = p.dirname(basePath);
    final ext = p.extension(basePath);
    final stem = p.basenameWithoutExtension(basePath);
    var suffix = 1;
    var candidate = basePath;
    while (await File(candidate).exists()) {
      candidate = p.join(dir, '$stem ($suffix)$ext');
      suffix += 1;
    }
    return _ResolvedIncomingPath(finalPath: candidate);
  }

  Future<void> _writeHistory({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
  }) async {
    if (!Get.isRegistered<HistoryService>()) return;
    await Get.find<HistoryService>().addEntry(
      TransferHistoryTableCompanion.insert(
        id: transferId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );
  }

  ActiveTransfer? _findTransfer(String id) =>
      activeTransfers.firstWhereOrNull((item) => item.id == id);

  void _putTransfer(ActiveTransfer transfer) {
    final index = activeTransfers.indexWhere((item) => item.id == transfer.id);
    if (index >= 0) {
      activeTransfers[index] = transfer;
    } else {
      activeTransfers.add(transfer);
    }
  }
}

class _OutgoingNearbyTransfer {
  const _OutgoingNearbyTransfer({
    required this.transferId,
    required this.payloadId,
    required this.file,
    required this.targetLabel,
  });

  final String transferId;
  final int payloadId;
  final ShareableFile file;
  final String targetLabel;
}

class _IncomingNearbyMeta {
  const _IncomingNearbyMeta({
    required this.payloadId,
    required this.transferId,
    required this.fileName,
    required this.relativePath,
    required this.size,
    required this.sha256,
    required this.senderUid,
    required this.senderDeviceId,
    required this.endpointId,
  });

  final int payloadId;
  final String transferId;
  final String fileName;
  final String? relativePath;
  final int size;
  final String? sha256;
  final String? senderUid;
  final String? senderDeviceId;
  final String endpointId;
}

class _ResolvedIncomingPath {
  const _ResolvedIncomingPath({
    required this.finalPath,
    this.skipped = false,
  });

  final String finalPath;
  final bool skipped;
}

class _AcceptedIncomingNearbyTransfer {
  const _AcceptedIncomingNearbyTransfer({
    required this.destinationDirectory,
    required this.duplicatePolicy,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
}
