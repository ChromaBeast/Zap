import 'dart:async';

import 'package:zap/l10n/app_copy.dart';

/// What a transfer card's action button does, independent of its label.
///
/// Widgets branch on this instead of the label text so a localized label
/// ("रद्द करें") still renders as the card's corner close.
enum TransferActionKind { cancel, retry, other }

/// Why a transfer failed; drives the card's recovery buttons.
enum TransferFailureReason { permission, timeout, checksum, other }

// Copy keys for the labels producers pass for these actions.
const _cancelCopyKey = 'ui35afca3b';
const _retryCopyKey = 'ui8036af59';

/// Kind for a producer-supplied label, used when the producer did not state
/// one. Compares against the copy the producer itself builds labels from, in
/// the locale active when the row is produced, plus the English source text.
TransferActionKind? inferTransferActionKind(String? label) {
  if (label == null) return null;
  final normalized = label.trim();
  if (normalized.isEmpty) return null;
  if (normalized == AppCopy.text(_cancelCopyKey) ||
      normalized.toLowerCase().startsWith('cancel')) {
    return TransferActionKind.cancel;
  }
  if (normalized == AppCopy.text(_retryCopyKey) ||
      normalized.toLowerCase().startsWith('retry')) {
    return TransferActionKind.retry;
  }
  return TransferActionKind.other;
}

/// Reason for an error caught where a failure is produced.
TransferFailureReason transferFailureReasonForError(Object error) {
  if (error is TimeoutException) return TransferFailureReason.timeout;
  return inferTransferFailureReason(error.toString()) ??
      TransferFailureReason.other;
}

/// Reason from the producer's raw (untranslated) status/detail text. Returns
/// null when nothing matches so callers can choose their own default.
TransferFailureReason? inferTransferFailureReason(String? raw) {
  if (raw == null) return null;
  final text = raw.toLowerCase();
  if (text.contains('permission')) return TransferFailureReason.permission;
  if (text.contains('timeout') || text.contains('timed out')) {
    return TransferFailureReason.timeout;
  }
  if (text.contains('checksum') || text.contains('verif')) {
    return TransferFailureReason.checksum;
  }
  return null;
}

/// "Cancel all": the user confirms once, then each running row's own cancel
/// action runs with its per-row confirmation skipped.
///
/// Every transport's cancel action checks [confirmed] synchronously before it
/// shows its own dialog, so the flag is only set while [run] invokes them.
abstract final class BulkTransferCancel {
  static bool _confirmed = false;

  /// True while [run] is invoking cancel actions.
  static bool get confirmed => _confirmed;

  /// Invokes [cancelActions] with per-row confirmation skipped.
  static void run(Iterable<void Function()> cancelActions) {
    final actions = cancelActions.toList(growable: false);
    _confirmed = true;
    try {
      for (final action in actions) {
        action();
      }
    } finally {
      _confirmed = false;
    }
  }
}
