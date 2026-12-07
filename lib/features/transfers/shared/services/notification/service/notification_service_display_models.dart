part of '../notification_service.dart';

/// One headline per stage keeps every transfer surface (Android, iOS, desktop,
/// live updates) saying the same thing, whatever status text a caller passed.
/// Returns null where the caller's own text is the best headline.
String? _transferStageHeadline(TransferNotificationStage stage, bool download) {
  return switch (stage) {
    TransferNotificationStage.preparing =>
      download ? AppCopy.text('ui2ac7a3f9') : AppCopy.text('ui444dd63a'),
    TransferNotificationStage.connecting =>
      download ? AppCopy.text('uie6cbf045') : AppCopy.text('ui980aa8d3'),
    TransferNotificationStage.waiting =>
      download ? AppCopy.text('ui1c282c33') : AppCopy.text('ui92a54e06'),
    TransferNotificationStage.transferring =>
      download ? AppCopy.text('uia4392345') : AppCopy.text('ui83fd00e9'),
    TransferNotificationStage.resuming =>
      download ? AppCopy.text('ui6e0a640c') : AppCopy.text('uif4f6d601'),
    TransferNotificationStage.finalizing =>
      download ? AppCopy.text('uid285f18e') : AppCopy.text('uiffb5b7dd'),
    TransferNotificationStage.completed =>
      download ? AppCopy.text('ui9ddc09b') : AppCopy.text('uie84a8faf'),
    TransferNotificationStage.failed =>
      download ? AppCopy.text('ui7f9bd4c') : AppCopy.text('uia62c1875'),
    TransferNotificationStage.skipped =>
      download ? AppCopy.text('ui36df4431') : AppCopy.text('ui3bd2fc46'),
    TransferNotificationStage.cancelled => AppCopy.text('ui35eb80b5'),
    TransferNotificationStage.request ||
    TransferNotificationStage.neutral =>
      null,
  };
}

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
  final callerText = AppCopy.translate(body.trim());
  final headline = _transferStageHeadline(resolvedStage, isDownload) ??
      (callerText.isEmpty ? AppCopy.text('uid95075eb') : callerText);
  // A failure's caller text is its reason ("Recipient could not save the
  // file"), so keep it in the expanded view instead of dropping it.
  final reason = resolvedStage == TransferNotificationStage.failed &&
          callerText.isNotEmpty &&
          callerText != headline
      ? callerText
      : null;
  final extraLines = <String>[
    if (reason != null) reason,
    if (detail != null && detail.trim().isNotEmpty) detail.trim(),
  ];

  final showsPercent = progress != null &&
      switch (resolvedStage) {
        TransferNotificationStage.transferring ||
        TransferNotificationStage.resuming =>
          true,
        TransferNotificationStage.neutral => ongoing,
        _ => false,
      };
  final progressText = showsPercent
      ? '$headline · ${_formatNotificationPercent(progress)}'
      : headline;
  final usesIndeterminate = _usesIndeterminateProgress(
    resolvedStage,
    ongoing: ongoing,
    indeterminate: indeterminate,
  );
  final visualState = _visualStateFor(resolvedStage);
  final direction = resolvedStage == TransferNotificationStage.request
      ? AppCopy.text('ui67dde974')
      : isDownload
          ? AppCopy.text('ui8061cac0')
          : AppCopy.text('ui349f4172');

  return _ResolvedTransferNotificationAppearance(
    stage: resolvedStage,
    visualState: visualState,
    color: resolvedStage == TransferNotificationStage.failed
        ? _notificationErrorAccent
        : _notificationAccent,
    body: headline,
    bigText: [progressText, ...extraLines].join('\n'),
    summaryText: direction,
    subText: direction,
    progressText: progressText,
    showNumericProgress: showsPercent,
    usesIndeterminateProgress: usesIndeterminate,
  );
}

bool _usesIndeterminateProgress(
  TransferNotificationStage stage, {
  required bool ongoing,
  required bool indeterminate,
}) {
  return switch (stage) {
    TransferNotificationStage.preparing => ongoing || indeterminate,
    TransferNotificationStage.connecting ||
    TransferNotificationStage.waiting ||
    TransferNotificationStage.finalizing =>
      true,
    TransferNotificationStage.neutral => indeterminate,
    _ => false,
  };
}

_TransferNotificationVisualState _visualStateFor(
  TransferNotificationStage stage,
) {
  return switch (stage) {
    TransferNotificationStage.completed =>
      _TransferNotificationVisualState.complete,
    TransferNotificationStage.failed => _TransferNotificationVisualState.error,
    TransferNotificationStage.request ||
    TransferNotificationStage.skipped ||
    TransferNotificationStage.cancelled =>
      _TransferNotificationVisualState.warning,
    _ => _TransferNotificationVisualState.inProgress,
  };
}

TransferNotificationStage _inferTransferNotificationStage({
  required String body,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
}) =>
    inferTransferNotificationStage(
      body: body,
      ongoing: ongoing,
      indeterminate: indeterminate,
      showCompleteIcon: showCompleteIcon,
      progress: progress,
    );
