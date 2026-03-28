part of '../notification_service.dart';

const Duration _transferRequestPayloadDedupWindow = Duration(seconds: 3);

extension NotificationServiceMessageData on NotificationService {
  void _handleMessageData(
    NotificationPayload payload, {
    bool coldStart = false,
  }) {
    _handleNotificationMessageData(this, payload, coldStart: coldStart);
  }
}

void _handleNotificationMessageData(
  NotificationService service,
  NotificationPayload payload, {
  bool coldStart = false,
}) {
  if (payload is! TransferRequestNotificationPayload) {
    return;
  }
  if (_isTransferRequestUiSuppressed(service, payload)) {
    return;
  }
  if (!_markTransferRequestPayloadAsFresh(service, payload)) {
    return;
  }

  final senderName = payload.senderName;
  final filename = payload.filename;
  Get.log(
    'Social Nudge received for $filename from $senderName (coldStart: $coldStart)',
  );

  final startupDelay = coldStart ? const Duration(seconds: 1) : Duration.zero;
  Future.delayed(startupDelay, () {
    Future.microtask(() async {
      final shownInPlace =
          await _tryShowIncomingDialogWithRetry(service, attempts: 1);
      if (shownInPlace) {
        return;
      }

      if (!_isMainShellActive()) {
        await ensureMainShellVisible();
      }

      Future.microtask(() => _tryShowIncomingDialogWithRetry(service));
      Future.delayed(const Duration(seconds: 2), () async {
        final shown = await _tryShowIncomingDialogWithRetry(service);
        if (!shown) {
          AppToast.info('$senderName wants to send you "$filename"');
        }
      });
    });
  });
}

bool _markTransferRequestPayloadAsFresh(
  NotificationService service,
  TransferRequestNotificationPayload payload,
) {
  final now = DateTime.now();
  service._recentTransferRequestPayloads.removeWhere((_, handledAt) {
    return now.difference(handledAt) > _transferRequestPayloadDedupWindow;
  });

  final handledAt =
      service._recentTransferRequestPayloads[_transferRequestKey(payload)];
  if (handledAt != null &&
      now.difference(handledAt) <= _transferRequestPayloadDedupWindow) {
    return false;
  }

  service._recentTransferRequestPayloads[_transferRequestKey(payload)] = now;
  return true;
}

Future<bool> _tryShowIncomingDialogWithRetry(
  NotificationService service, {
  int attempts = 6,
  Duration delay = const Duration(milliseconds: 300),
}) async {
  _ensureIncomingControllersRegistered();
  if (Get.isRegistered<TransferRequestService>()) {
    try {
      await Get.find<TransferRequestService>().refreshPendingRequests();
    } catch (_) {}
  }

  for (var i = 0; i < attempts; i += 1) {
    try {
      if (Get.isRegistered<FriendShareController>()) {
        final controller = Get.find<FriendShareController>();
        if (controller.promptIncomingRequestDialog()) {
          return true;
        }
      }
      if (Get.isRegistered<RemoteShareController>()) {
        final controller = Get.find<RemoteShareController>();
        if (controller.promptIncomingRequestDialog()) {
          return true;
        }
      }
    } catch (_) {}
    await Future.delayed(delay);
  }
  return false;
}

void _ensureIncomingControllersRegistered() {
  if (!Get.isRegistered<TransferRequestService>()) {
    Get.put(TransferRequestService(), permanent: true);
  }
  if (!Get.isRegistered<TransferProgressService>()) {
    Get.put(TransferProgressService(), permanent: true);
  }
  if (!Get.isRegistered<FriendShareController>()) {
    Get.put(FriendShareController(), permanent: true);
  }
  if (!Get.isRegistered<RemoteShareController>()) {
    Get.put(RemoteShareController(), permanent: true);
  }
}
