part of '../notification_service.dart';

_ResolvedTransferNotificationAppearance _resolveTransferNotificationAppearance({
  required String body,
  required String? detail,
  required bool isDownload,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
  TransferNotificationStage? stage,
}) {
  final resolvedStage = stage ??
      _inferTransferNotificationStage(
        body: body,
        ongoing: ongoing,
        indeterminate: indeterminate,
        showCompleteIcon: showCompleteIcon,
        progress: progress,
      );
  final baseBody = body.trim().isEmpty ? 'Transfer update' : body.trim();
  final baseBigText = (detail == null || detail.trim().isEmpty)
      ? baseBody
      : '$baseBody\n${detail.trim()}';

  switch (resolvedStage) {
    case TransferNotificationStage.request:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF1D4ED8),
        body: baseBody,
        bigText: baseBigText,
        summaryText: 'Action needed on this device',
        subText: 'Incoming request',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.preparing:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFB45309),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Preparing to receive' : 'Preparing to send',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: ongoing || indeterminate,
      );
    case TransferNotificationStage.connecting:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFB45309),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Connecting to sender' : 'Connecting to recipient',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.waiting:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFCA8A04),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Accepted. Waiting for sender'
            : 'Waiting for approval',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.transferring:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF0F766E),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Receiving on this device' : 'Sending to recipient',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.resuming:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF0F766E),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Resuming receive' : 'Resuming send',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.finalizing:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFD97706),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Saving to this device'
            : 'Waiting for recipient save confirmation',
        subText: isDownload ? 'Finalizing receive' : 'Finalizing send',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.completed:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.complete,
        color: const ui.Color(0xFF15803D),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Saved on this device' : 'Saved on recipient device',
        subText: 'Transfer complete',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.skipped:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF64748B),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Existing file kept on this device'
            : 'Recipient kept the existing file',
        subText: 'Transfer skipped',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.failed:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.error,
        color: const ui.Color(0xFFB91C1C),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Could not save on this device'
            : 'Recipient could not save the file',
        subText: 'Transfer failed',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.cancelled:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF6B7280),
        body: baseBody,
        bigText: baseBigText,
        summaryText: 'Transfer cancelled',
        subText: 'Transfer stopped',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.neutral:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF2563EB),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        subText: 'Transfer update',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null && ongoing,
        usesIndeterminateProgress: indeterminate,
      );
  }
}
