import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

abstract class IncomingTransferRequestStore {
  List<TransferRequest> get incomingRequests;
  Future<void> refreshPendingRequests();
}

abstract class IncomingTransferRuntime {
  void ensureReady();
  bool promptFriendIncomingRequestDialog();
  bool promptRemoteIncomingRequestDialog();
  Future<bool> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    required bool allowUiFeedback,
  });
}

class IncomingTransferWorkflowService extends AppResource {
  final IncomingTransferRequestStore _requestStore;
  final IncomingTransferRuntime _runtime;

  IncomingTransferWorkflowService({
    required IncomingTransferRequestStore requestStore,
    required IncomingTransferRuntime runtime,
  })  : _requestStore = requestStore,
        _runtime = runtime;

  void ensureRuntimeReady() {
    _runtime.ensureReady();
  }

  Future<bool> refreshPendingRequests() async {
    ensureRuntimeReady();
    try {
      await _requestStore.refreshPendingRequests();
      return true;
    } catch (e) {
      Zap.log(
          'IncomingTransferWorkflowService: refreshPendingRequests failed: $e');
      return false;
    }
  }

  Future<bool> promptIncomingRequestDialog({
    int attempts = 6,
    Duration delay = const Duration(milliseconds: 300),
  }) async {
    ensureRuntimeReady();
    try {
      await _requestStore.refreshPendingRequests();
    } catch (e) {
      Zap.log(
          'IncomingTransferWorkflowService: promptIncomingRequestDialog refresh failed: $e');
    }

    for (var i = 0; i < attempts; i += 1) {
      try {
        if (_runtime.promptFriendIncomingRequestDialog()) return true;
        if (_runtime.promptRemoteIncomingRequestDialog()) return true;
      } catch (e) {
        // Retried below, but a prompt that keeps throwing must be visible.
        Zap.log(
            'IncomingTransferWorkflowService: prompt attempt $i failed: $e');
      }
      await Future.delayed(delay);
    }
    return false;
  }

  Future<TransferRequest?> resolvePendingRequest(
    TransferRequestNotificationPayload payload, {
    int attempts = 1,
    Duration delay = Duration.zero,
  }) async {
    ensureRuntimeReady();

    for (var attempt = 0; attempt < attempts; attempt += 1) {
      try {
        await _requestStore.refreshPendingRequests();
      } catch (e) {
        Zap.log(
            'IncomingTransferWorkflowService: resolvePendingRequest refresh failed: $e');
      }
      final request =
          _matchPendingRequest(payload, _requestStore.incomingRequests);
      if (request != null) {
        return request;
      }
      if (attempt + 1 < attempts && delay > Duration.zero) {
        await Future.delayed(delay);
      }
    }

    return null;
  }

  Future<bool> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    bool allowUiFeedback = true,
  }) async {
    ensureRuntimeReady();
    return _runtime.handleIncomingRequestAction(
      request,
      accept: accept,
      allowUiFeedback: allowUiFeedback,
    );
  }
}

TransferRequest? _matchPendingRequest(
  TransferRequestNotificationPayload payload,
  List<TransferRequest> requests,
) {
  final requestId = payload.requestId?.trim();
  if (requestId != null && requestId.isNotEmpty) {
    for (final request in requests) {
      if (request.id == requestId && request.isPending) {
        return request;
      }
    }
    // The named request is gone. Another one from the same sender may carry
    // the same first file name but is not what the user tapped on.
    return null;
  }

  // Older notifications carry no request id. Requests hold the cleaned name,
  // the notification the one the sender wrote.
  final notifiedName = TransferStringUtils.sanitizeFilename(payload.filename);
  for (final request in requests) {
    if (!request.isPending) continue;
    final senderMatches =
        payload.senderId == null || request.senderId == payload.senderId;
    final fileName = request.files.isNotEmpty
        ? request.files.first.fileName
        : request.fileName;
    if (senderMatches && fileName == notifiedName) {
      if (payload.fileCount != null &&
          request.files.length != payload.fileCount) {
        continue;
      }
      if (payload.totalSize != null && request.totalSize != payload.totalSize) {
        continue;
      }
      return request;
    }
  }

  return null;
}
