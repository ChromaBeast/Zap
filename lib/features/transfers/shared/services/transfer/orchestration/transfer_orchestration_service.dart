import 'dart:async';

import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/state/zap.dart';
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
  final GetStorage _storage;
  final Map<String, _PendingOutgoingRequest> _pendingRequests = {};
  final Map<String, String> _requestKeysById = {};
  final Map<String, DateTime> _lastNudges = {};

  TransferOrchestrationService({
    AuthService? authService,
    TransferRequestService? requestService,
    DirectTransferService? directTransferService,
    DeviceService? deviceService,
    GetStorage? storage,
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _requestService = requestService ?? Zap.find<TransferRequestService>(),
        _directTransferService =
            directTransferService ?? Zap.find<DirectTransferService>(),
        _deviceService = deviceService ??
            (Zap.isRegistered<DeviceService>()
                ? Zap.find<DeviceService>()
                : null),
        _storage = storage ?? GetStorage();

  static TransferOrchestrationService resolve({
    TransferOrchestrationService? orchestration,
    AuthService? authService,
    TransferRequestService? requestService,
    DirectTransferService? directTransferService,
    DeviceService? deviceService,
    GetStorage? storage,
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
      storage: storage,
    );
  }

  @override
  void onInit() {
    super.onInit();
    _hydratePendingRequests();
  }

  void _hydratePendingRequests() {
    try {
      final data =
          _storage.read<Map<String, dynamic>>('transfer.pendingRequests.v1');
      if (data != null) {
        data.forEach((key, value) {
          if (value is Map<String, dynamic>) {
            final request = _PendingOutgoingRequest.fromJson(value);
            if (!request.isExpired) {
              _pendingRequests[key] = request;
              _requestKeysById[request.requestId] = key;
            }
          }
        });
      }
    } catch (e) {
      Zap.log('TransferOrchestration: failed to hydrate pending requests: $e');
    }
  }

  void _savePendingRequests() {
    try {
      final data = <String, Map<String, dynamic>>{};
      _pendingRequests.forEach((key, request) {
        if (!request.isExpired) {
          data[key] = request.toJson();
        }
      });
      _storage.write('transfer.pendingRequests.v1', data);
    } catch (e) {
      Zap.log('TransferOrchestration: failed to save pending requests: $e');
    }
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
    if (cached != null && cached.isExpired) {
      _pendingRequests.remove(key);
      _requestKeysById.remove(cached.requestId);
      _savePendingRequests();
    }
    if (cached != null && !cached.isExpired) {
      if (_shouldSendNudge('friend:$recipientUid')) {
        _lastNudges['friend:$recipientUid'] = DateTime.now();
        unawaited(sendNudge(cached.requestId));
      }
      return TransferRequestDispatchResult(
        requestId: cached.requestId,
        reusedExisting: true,
      );
    }

    final created = await _requestService.sendRequestDetailed(
      recipientUid: recipientUid,
      fileName: fileName,
      fileSize: fileSize,
      senderTransferId: senderTransferId,
      files: files,
      senderDeviceId: _deviceService?.currentDeviceId,
    );
    final requestId = created.requestId;
    _requestService.recordRequestSent(recipientUid);
    _pendingRequests[key] = _PendingOutgoingRequest(
      requestId: requestId,
      createdAt: DateTime.now(),
    );
    _requestKeysById[requestId] = key;
    _savePendingRequests();
    // Current servers push the notification from CreateTransferRequest, so a
    // separate nudge is only needed for older servers.
    if (created.serverNotified) {
      _lastNudges['friend:$recipientUid'] = DateTime.now();
    } else if (_shouldSendNudge('friend:$recipientUid')) {
      _lastNudges['friend:$recipientUid'] = DateTime.now();
      unawaited(sendNudge(requestId));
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
      _savePendingRequests();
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

  Map<String, dynamic> toJson() {
    return {
      'requestId': requestId,
      'createdAtMs': createdAt.millisecondsSinceEpoch,
    };
  }

  factory _PendingOutgoingRequest.fromJson(Map<String, dynamic> json) {
    return _PendingOutgoingRequest(
      requestId: json['requestId'] as String? ?? '',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        json['createdAtMs'] as int? ?? 0,
      ),
    );
  }

  bool get isExpired => DateTime.now()
      .isAfter(createdAt.add(TransferOrchestrationService._pendingRequestTtl));
}
