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
  final baseBody =
      AppCopy.translate(body.trim().isEmpty ? 'Transfer update' : body.trim());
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
        summaryText: AppCopy.text('uid6a53243'),
        subText: AppCopy.text('ui67dde974'),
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
        summaryText: isDownload
            ? AppCopy.text('ui2ac7a3f9')
            : AppCopy.text('ui444dd63a'),
        subText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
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
        summaryText: isDownload
            ? AppCopy.text('uie6cbf045')
            : AppCopy.text('ui980aa8d3'),
        subText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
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
            ? AppCopy.text('ui1c282c33')
            : AppCopy.text('ui92a54e06'),
        subText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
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
        summaryText: isDownload
            ? AppCopy.text('ui38be57e4')
            : AppCopy.text('ui5d93a339'),
        subText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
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
        summaryText: isDownload
            ? AppCopy.text('ui6e0a640c')
            : AppCopy.text('uif4f6d601'),
        subText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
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
            ? AppCopy.text('uid285f18e')
            : AppCopy.text('uia613a292'),
        subText: isDownload
            ? AppCopy.text('ui652ef2f5')
            : AppCopy.text('ui4a9494b6'),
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
            isDownload ? AppCopy.text('ui9ddc09b') : AppCopy.text('uib3eed218'),
        subText: AppCopy.text('ui699ef19'),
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
            ? AppCopy.text('ui36df4431')
            : AppCopy.text('ui3bd2fc46'),
        subText: AppCopy.text('uia5d944ca'),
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
            ? AppCopy.text('uia16b60bf')
            : AppCopy.text('ui1cd10190'),
        subText: AppCopy.text('ui8f6e8163'),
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
        summaryText: AppCopy.text('ui35eb80b5'),
        subText: AppCopy.text('ui5290260f'),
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
        summaryText: isDownload
            ? AppCopy.text('ui8061cac0')
            : AppCopy.text('ui349f4172'),
        subText: AppCopy.text('uid95075eb'),
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null && ongoing,
        usesIndeterminateProgress: indeterminate,
      );
  }
}
