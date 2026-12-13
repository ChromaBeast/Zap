part of 'transfer_progress_item.dart';

class _TransferMetricsData {
  const _TransferMetricsData({
    required this.bytesLabel,
    required this.speedLabel,
    required this.etaLabel,
    this.batchLabel = '',
  });

  final String bytesLabel;
  final String speedLabel;

  /// Card-face label: time left, Calculating… or Stalled; empty when the
  /// phase has no time left to show.
  final String etaLabel;
  final String batchLabel;

  /// Numbers shown only once the card is opened.
  List<String> get details => [batchLabel, bytesLabel, speedLabel]
      .where((label) => label.isNotEmpty)
      .toList(growable: false);
}

String _formatBytes(int bytes) {
  final abs = bytes.abs();
  if (abs >= 1024 * 1024 * 1024) {
    return '${LocaleFormat.fixed(bytes / (1024 * 1024 * 1024), 1)} GB';
  }
  if (abs >= 1024 * 1024) {
    return '${LocaleFormat.fixed(bytes / (1024 * 1024), 1)} MB';
  }
  if (abs >= 1024) {
    return '${LocaleFormat.fixed(bytes / 1024, 0)} KB';
  }
  return '$bytes B';
}

/// A localized remaining time, such as "2 min 5 s". The caller adds "left"
/// through uiTransferTimeLeft, so this never says it.
String _formatEta(int seconds) {
  if (seconds <= 0) return '';
  String unit(String key, int value) => AppCopy.text(key, ['$value']);
  if (seconds < 60) return unit('uiDurationSeconds', seconds);
  final minutes = seconds ~/ 60;
  final remainingSec = seconds % 60;
  if (minutes < 60) {
    return remainingSec == 0
        ? unit('uiDurationMinutes', minutes)
        : '${unit('uiDurationMinutes', minutes)} '
            '${unit('uiDurationSeconds', remainingSec)}';
  }
  final hours = minutes ~/ 60;
  final remainingMin = minutes % 60;
  return remainingMin == 0
      ? unit('uiDurationHours', hours)
      : '${unit('uiDurationHours', hours)} '
          '${unit('uiDurationMinutes', remainingMin)}';
}

_TransferMetricsData _buildTransferProgressMetrics(
  ActiveTransfer transfer, [
  TransferEtaState? etaState,
]) {
  final transferred = transfer.transferredBytes;
  final total = transfer.totalBytes;
  final speed = (transfer.averageSpeedBps ?? 0) > 0
      ? transfer.averageSpeedBps
      : transfer.currentSpeedBps;

  final bytesLabel = (transferred != null && total != null && total > 0)
      ? '${_formatBytes(transferred)} / ${_formatBytes(total)}'
      : total != null && total > 0
          ? _formatBytes(total)
          : transfer.phase == TransferUiPhase.transferring
              ? AppCopy.text(transfer.isDownload
                  ? 'uiTransferReceivingNow'
                  : 'uiTransferSendingNow')
              : '';

  final running =
      transfer.phase == TransferUiPhase.transferring && transfer.progress < 1.0;
  final stalled = running && etaState == TransferEtaState.stalled;
  final speedLabel = transfer.phase == TransferUiPhase.transferring &&
          !stalled &&
          speed != null &&
          speed > 0
      ? TransferProgressFormatting.speed(speed)
      : '';
  final canEstimate = transfer.phase == TransferUiPhase.transferring &&
      transfer.progress >= 0.03 &&
      transfer.progress < 1.0;
  final etaText =
      canEstimate ? _formatEta(transfer.etaRemaining?.inSeconds ?? 0) : '';

  // No estimate yet is "Calculating…", never a blank or a fake "0 s".
  final etaLabel = stalled
      ? AppCopy.text('uiStalled')
      : etaText.isNotEmpty
          ? AppCopy.text('uiTransferTimeLeft', [etaText])
          : running && total != null && total > 0
              ? AppCopy.text('uiCalculating')
              : '';

  final batchCount = transfer.batchCount ?? 0;
  final batchIndex = transfer.batchIndex ?? 0;
  final batchLabel = batchCount > 1 && batchIndex > 0
      ? AppCopy.text('ui7e289577', ['$batchIndex', '$batchCount'])
      : '';

  return _TransferMetricsData(
    bytesLabel: bytesLabel,
    speedLabel: speedLabel,
    etaLabel: etaLabel,
    batchLabel: batchLabel,
  );
}

/// Builds a clean subtitle for secondary context or non-transferring phases.
String _buildTransferSubtitle(ActiveTransfer transfer) {
  final phase = transfer.phase;
  final total = transfer.totalBytes;
  final target = transfer.targetLabel?.trim() ?? '';

  if (phase == TransferUiPhase.completed) {
    final action = AppCopy.text(
        transfer.isDownload ? 'ui5cf817d2' : 'uie28dfb9f'); // Received/Sent
    return total == null ? action : '$action  •  ${_formatBytes(total)}';
  }
  if (phase == TransferUiPhase.failed) return AppCopy.text('ui8f6e8163');
  if (phase == TransferUiPhase.cancelled) return AppCopy.text('uia62b09bc');

  if (phase == TransferUiPhase.waiting && transfer.isDownload) {
    return target.isEmpty
        ? AppCopy.text('uiTransferWaitingForSender')
        : AppCopy.text('uiTransferWaitingForNamed', [target]);
  }
  if (target.isNotEmpty) {
    return AppCopy.text(
        transfer.isDownload ? 'uiTransferFromTarget' : 'uiTransferToTarget',
        [target]);
  }
  return AppCopy.text(
      transfer.isDownload ? 'uiTransferReceiving' : 'uiTransferSending');
}

/// The row's detail line. A failed row without one still says what happened
/// and what to do next, instead of a bare "Transfer failed".
String? _transferDetailFor(ActiveTransfer transfer) {
  final detail = transfer.detail;
  if (transfer.phase != TransferUiPhase.failed) return detail;
  // Failure details can carry raw exception text; show it only when it
  // reads as a sentence for people.
  final readable =
      detail == null ? null : ErrorFeedbackMapper.readableDetail(detail);
  if (readable != null) return readable;
  final resendHint = transfer.isDownload ? askToResendHint(transfer) : null;
  if (resendHint != null) {
    return '${AppCopy.text('uiConnectionDroppedBeforeFinish')} '
        '$resendHint';
  }
  return AppCopy.text(transfer.isDownload
      ? 'uiTransferFailedReceiveHint'
      : 'uiTransferFailedSendHint');
}
