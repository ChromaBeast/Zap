part of '../notification_service.dart';

extension NotificationServiceTransferRequestActions on NotificationService {
  Future<void> _handleNotificationResponse(NotificationResponse details) async {
    if (details.payload == null) return;

    try {
      final payload = NotificationPayload.tryParse(details.payload!);
      if (payload == null) return;

      final actionId = details.actionId;
      if (actionId == NotificationService.acceptTransferActionId ||
          actionId == NotificationService.declineTransferActionId) {
        await _handleTransferRequestAction(
          this,
          payload,
          accept: actionId == NotificationService.acceptTransferActionId,
        );
        return;
      }

      _handleNotificationMessageData(this, payload);
    } catch (e) {
      Get.log('NotificationService: Failed to parse payload: $e');
    }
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
  }

  for (final request in requests) {
    if (!request.isPending) continue;
    final senderMatches =
        payload.senderId == null || request.senderId == payload.senderId;
    final fileName = request.files.isNotEmpty
        ? request.files.first.fileName
        : request.fileName;
    if (senderMatches && fileName == payload.filename) {
      return request;
    }
  }

  return null;
}

Future<TransferRequest?> _resolvePendingRequest(
  NotificationService service,
  TransferRequestNotificationPayload payload, {
  int attempts = 1,
  Duration delay = Duration.zero,
}) async {
  _ensureIncomingControllersRegistered();
  final requestService = Get.find<TransferRequestService>();

  for (var attempt = 0; attempt < attempts; attempt += 1) {
    if (Get.isRegistered<TransferRequestService>()) {
      await requestService.refreshPendingRequests();
    }

    final request =
        _matchPendingRequest(payload, requestService.incomingRequests);
    if (request != null) {
      return request;
    }
    if (attempt + 1 < attempts && delay > Duration.zero) {
      await Future.delayed(delay);
    }
  }

  return null;
}

Future<void> _handleTransferRequestAction(
  NotificationService service,
  NotificationPayload payload, {
  required bool accept,
}) async {
  if (payload is! TransferRequestNotificationPayload) {
    _handleNotificationMessageData(service, payload);
    return;
  }

  _suppressTransferRequestUiFor(service, payload);
  await _cancelNotificationKey(service, _transferRequestKey(payload));

  final request = await _resolvePendingRequest(
    service,
    payload,
    attempts: _transferRequestResolveRetryAttempts,
    delay: _transferRequestResolveRetryDelay,
  );
  if (request == null) {
    AppToast.info('Transfer request is no longer available');
    return;
  }

  if (!Get.isRegistered<FriendShareController>()) {
    _ensureIncomingControllersRegistered();
  }

  try {
    await Get.find<FriendShareController>().handleIncomingRequestAction(
      request,
      accept: accept,
    );
    if (!accept) {
      AppToast.info('Transfer declined');
    }
  } catch (e) {
    AppToast.error(
      accept ? 'Failed to accept transfer' : 'Failed to decline transfer',
      detail: e.toString(),
    );
  }
}
