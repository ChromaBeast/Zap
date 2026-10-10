import 'package:zap/l10n/app_copy.dart';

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
        return AppCopy.text('ui98bfff6f');
      case TransferUiPhase.waiting:
        return AppCopy.text('uic9450e48');
      case TransferUiPhase.transferring:
        return AppCopy.text('uiabc58ffc');
      case TransferUiPhase.verifying:
        return AppCopy.text('ui299ee3d4');
      case TransferUiPhase.completed:
        return AppCopy.text('uiec88aab2');
      case TransferUiPhase.failed:
        return AppCopy.text('ui5579c3d4');
      case TransferUiPhase.cancelled:
        return AppCopy.text('uia62b09bc');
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
        return AppCopy.text('uied8ccc73');
      case TransferUiPhase.waiting:
        return AppCopy.text('ui4a737cc6');
      case TransferUiPhase.transferring:
        return AppCopy.text('uib0a79728');
      case TransferUiPhase.verifying:
        return AppCopy.text('uic9bf778');
      case TransferUiPhase.completed:
        return AppCopy.text('ui6dc68a8b');
      case TransferUiPhase.failed:
        return AppCopy.text('ui675d458e');
      case TransferUiPhase.cancelled:
        return AppCopy.text('ui5207cfce');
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
