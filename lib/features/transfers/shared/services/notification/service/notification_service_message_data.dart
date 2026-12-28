part of '../notification_service.dart';

const Duration _transferRequestPayloadDedupWindow = Duration(seconds: 3);

extension NotificationServiceMessageData on NotificationService {
  void _handleMessageData(
    NotificationPayload payload, {
    bool coldStart = false,
    bool restoreContext = false,
  }) {
    _handleNotificationMessageData(
      this,
      payload,
      coldStart: coldStart,
      restoreContext: restoreContext,
    );
  }
}

void _handleNotificationMessageData(
  NotificationService service,
  NotificationPayload payload, {
  bool coldStart = false,
  bool restoreContext = false,
}) {
  if (payload is TransferActivityNotificationPayload) {
    if (!restoreContext) {
      return;
    }
    final targetIndex =
        payload.preferredTabIndex ?? (payload.isComplete ? 2 : 0);
    Future.microtask(() async {
      await focusMainShellTab(targetIndex);
      if (payload.isComplete &&
          payload.fileName.isNotEmpty &&
          Zap.isRegistered<HistoryFeatureState>()) {
        Zap.find<HistoryFeatureState>().searchQuery.value = payload.fileName;
      }
    });
    return;
  }

  if (payload is! TransferRequestNotificationPayload) {
    return;
  }
  if (_isForAnotherAccount(payload)) {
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
  Zap.log(
    'Social Nudge received for $filename from $senderName (coldStart: $coldStart)',
  );

  final startupDelay = coldStart ? const Duration(seconds: 1) : Duration.zero;
  Future.delayed(startupDelay, () {
    Future.microtask(() async {
      if (restoreContext) {
        await focusMainShellTab(MainShellState.homeIndex);
      }
      final shownInPlace =
          await _tryShowIncomingDialogWithRetry(service, attempts: 1);
      if (shownInPlace) {
        return;
      }

      if (!_isMainShellActive()) {
        await ensureMainShellVisible();
        if (restoreContext) {
          await focusMainShellTab(MainShellState.homeIndex);
        }
      }

      Future.microtask(() => _tryShowIncomingDialogWithRetry(service));
      Future.delayed(const Duration(seconds: 2), () async {
        final shown = await _tryShowIncomingDialogWithRetry(service);
        if (!shown) {
          AppToast.info(AppCopy.text(
              'ui76965f17', [(senderName).toString(), (filename).toString()]));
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
  if (!Zap.isRegistered<IncomingTransferWorkflowService>()) {
    return false;
  }
  return Zap.find<IncomingTransferWorkflowService>()
      .promptIncomingRequestDialog(
    attempts: attempts,
    delay: delay,
  );
}
