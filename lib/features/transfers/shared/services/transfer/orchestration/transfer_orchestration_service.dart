import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

class TransferOrchestrationService extends AppResource {
  static const Duration _pendingRequestTtl = Duration(minutes: 5);
  static const Duration _nudgeDebounce = Duration(seconds: 30);

  final AuthService _authService;
  final TransferRequestService _requestService;
  final DirectTransferService _directTransferService;
  final DeviceService? _deviceService;
  final Map<String, _PendingOutgoingRequest> _pendingRequests = {};
  final Map<String, String> _requestKeysById = {};
  final Map<String, DateTime> _lastNudges = {};

  TransferOrchestrationService({
    AuthService? authService,
    TransferRequestService? requestService,
    DirectTransferService? directTransferService,
    DeviceService? deviceService,
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _requestService = requestService ?? Zap.find<TransferRequestService>(),
        _directTransferService =
            directTransferService ?? Zap.find<DirectTransferService>(),
        _deviceService = deviceService ??
            (Zap.isRegistered<DeviceService>()
                ? Zap.find<DeviceService>()
                : null);

  static TransferOrchestrationService resolve({
    TransferOrchestrationService? orchestration,
    AuthService? authService,
    TransferRequestService? requestService,
    DirectTransferService? directTransferService,
    DeviceService? deviceService,
  }) {
    if (orchestration != null) return orchestration;
    if (Zap.isRegistered<TransferOrchestrationService>()) {
      return Zap.find<TransferOrchestrationService>();
    }
    return TransferOrchestrationService(
      authService: authService,
      requestService: requestService,
      directTransferService: directTransferService,
      deviceService: deviceService,
    );
  }

  Future<TransferRequestDispatchResult> ensureFriendRequest({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
    required Future<void> Function(String requestId) sendNudge,
  }) async {
    final key = _friendRequestKey(
      recipientUid: recipientUid,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
    );
    final cached = _pendingRequests[key];
    // C5 fix: evict both map entries on expiry to prevent orphaned requestIds
    // accumulating in _requestKeysById until an explicit markRequestResolved().
    if (cached != null && cached.isExpired) {
      _pendingRequests.remove(key);
      _requestKeysById.remove(cached.requestId);
    }
    if (cached != null && !cached.isExpired) {
      if (_shouldSendNudge('friend:$recipientUid')) {
        await sendNudge(cached.requestId);
        _lastNudges['friend:$recipientUid'] = DateTime.now();
      }
      return TransferRequestDispatchResult(
        requestId: cached.requestId,
        reusedExisting: true,
      );
    }

    final requestId = await _requestService.sendRequest(
      recipientUid: recipientUid,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
      senderDeviceId: _deviceService?.currentDeviceId,
    );
    _requestService.recordRequestSent(recipientUid);
    _pendingRequests[key] = _PendingOutgoingRequest(
      requestId: requestId,
      createdAt: DateTime.now(),
    );
    _requestKeysById[requestId] = key;
    if (_shouldSendNudge('friend:$recipientUid')) {
      await sendNudge(requestId);
      _lastNudges['friend:$recipientUid'] = DateTime.now();
    }
    return TransferRequestDispatchResult(
      requestId: requestId,
      reusedExisting: false,
    );
  }

  Future<bool> sendDeviceNudgeIfNeeded({
    required String recipientUid,
    required String recipientDeviceId,
    required String fileName,
    required Future<void> Function() send,
  }) async {
    final target = DirectTransferTarget(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      displayName: recipientUid,
    );
    final key = 'device:$recipientUid:$recipientDeviceId';
    if (_directTransferService.hasReusableWarmConnection(target) ||
        !_shouldSendNudge(key)) {
      return false;
    }
    await send();
    _lastNudges[key] = DateTime.now();
    return true;
  }

  void markRequestResolved(String requestId) {
    final key = _requestKeysById.remove(requestId);
    if (key != null) {
      _pendingRequests.remove(key);
    }
  }

  bool _shouldSendNudge(String key) {
    final last = _lastNudges[key];
    if (last == null) return true;
    return DateTime.now().difference(last) >= _nudgeDebounce;
  }

  String _friendRequestKey({
    required String recipientUid,
    required String fileName,
    required int fileSize,
    String? senderTransferId,
    List<TransferRequestFile>? files,
  }) {
    final senderUid = _authService.currentUser?.uid ?? 'anon';
    final fileFingerprint = files == null || files.isEmpty
        ? '$fileName|$fileSize|${senderTransferId ?? ''}'
        : files
            .map((file) =>
                '${file.fileName}|${file.fileSize}|${file.senderTransferId ?? ''}')
            .join(',');
    return '$senderUid::$recipientUid::$fileFingerprint';
  }
}

class TransferRequestDispatchResult {
  const TransferRequestDispatchResult({
    required this.requestId,
    required this.reusedExisting,
  });

  final String requestId;
  final bool reusedExisting;
}

class _PendingOutgoingRequest {
  const _PendingOutgoingRequest({
    required this.requestId,
    required this.createdAt,
  });

  final String requestId;
  final DateTime createdAt;

  bool get isExpired => DateTime.now()
      .isAfter(createdAt.add(TransferOrchestrationService._pendingRequestTtl));
}
