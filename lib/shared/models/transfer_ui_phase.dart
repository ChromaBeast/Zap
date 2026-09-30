enum TransferUiPhase {
  preparing,
  waiting,
  transferring,
  verifying,
  completed,
  failed,
  cancelled,
}

extension TransferUiPhasePresentation on TransferUiPhase {
  String get label {
    switch (this) {
      case TransferUiPhase.preparing:
        return 'Preparing';
      case TransferUiPhase.waiting:
        return 'Waiting';
      case TransferUiPhase.transferring:
        return 'Transferring';
      case TransferUiPhase.verifying:
        return 'Verifying';
      case TransferUiPhase.completed:
        return 'Completed';
      case TransferUiPhase.failed:
        return 'Failed';
      case TransferUiPhase.cancelled:
        return 'Cancelled';
    }
  }

  bool get isTerminal {
    switch (this) {
      case TransferUiPhase.completed:
      case TransferUiPhase.failed:
      case TransferUiPhase.cancelled:
        return true;
      case TransferUiPhase.preparing:
      case TransferUiPhase.waiting:
      case TransferUiPhase.transferring:
      case TransferUiPhase.verifying:
        return false;
    }
  }

  String get nextStepHint {
    switch (this) {
      case TransferUiPhase.preparing:
        return 'Preparing secure channel';
      case TransferUiPhase.waiting:
        return 'Waiting for peer confirmation';
      case TransferUiPhase.transferring:
        return 'Moving files now';
      case TransferUiPhase.verifying:
        return 'Running integrity checks';
      case TransferUiPhase.completed:
        return 'Receipt available in History';
      case TransferUiPhase.failed:
        return 'Retry from action buttons';
      case TransferUiPhase.cancelled:
        return 'Resume or resend from History';
    }
  }
}

TransferUiPhase inferTransferUiPhase(String status) {
  final normalized = status.trim().toLowerCase();
  if (normalized.startsWith('completed') ||
      normalized == 'done' ||
      normalized.contains('saved')) {
    return TransferUiPhase.completed;
  }
  if (normalized.startsWith('cancelled') || normalized.startsWith('canceled')) {
    return TransferUiPhase.cancelled;
  }
  if (normalized.startsWith('failed') ||
      normalized.startsWith('rejected') ||
      normalized.startsWith('transfer unavailable') ||
      normalized.contains('timed out') ||
      normalized.contains('rate limited')) {
    return TransferUiPhase.failed;
  }
  if (normalized.contains('verify') ||
      normalized.contains('verification') ||
      normalized.contains('finaliz')) {
    return TransferUiPhase.verifying;
  }
  if (normalized.contains('waiting') ||
      normalized.contains('queued') ||
      normalized.contains('decision') ||
      normalized.contains('approval') ||
      normalized.contains('accept')) {
    return TransferUiPhase.waiting;
  }
  if (normalized.contains('sending') ||
      normalized.contains('receiving') ||
      normalized.contains('transferring') ||
      normalized.contains('uploading') ||
      normalized.contains('downloading') ||
      normalized.contains('connecting') ||
      normalized.contains('resuming') ||
      normalized.contains('recovery')) {
    return TransferUiPhase.transferring;
  }
  return TransferUiPhase.preparing;
}
