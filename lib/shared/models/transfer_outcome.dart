/// How a finished transfer ended. History rows store [token] in their
/// free-text `status` column; [parseTransferOutcome] reads both canonical
/// tokens and the legacy spellings older builds wrote.
enum TransferOutcome {
  completed('completed'),
  skipped('skipped'),
  failed('failed'),
  cancelled('cancelled'),
  timedOut('timedout'),
  rejected('rejected');

  const TransferOutcome(this.token);

  /// Canonical lowercase value persisted in the history `status` column.
  final String token;

  /// Completed and skipped (the file was already there) both count as success.
  bool get isSuccess =>
      this == TransferOutcome.completed || this == TransferOutcome.skipped;

  bool get isFailure => !isSuccess;

  /// Outcomes a resend can fix once the peer is reachable again. A rejection
  /// was the peer's choice, so it is never retried automatically.
  bool get isRetryable =>
      this == TransferOutcome.failed ||
      this == TransferOutcome.cancelled ||
      this == TransferOutcome.timedOut;
}

/// Canonical tokens of every terminal outcome, for SQL `IN (...)` filters.
final List<String> terminalTransferOutcomeTokens = List.unmodifiable(
  TransferOutcome.values.map((outcome) => outcome.token),
);

/// Parses a stored or legacy status string. Returns null for empty, pending
/// or unrecognised values (the transfer is not known to be finished).
TransferOutcome? parseTransferOutcome(String? status) {
  final normalized = (status ?? '').trim().toLowerCase();
  if (normalized.isEmpty) return null;
  if (normalized.contains('cancel')) return TransferOutcome.cancelled;
  if (normalized.contains('timeout') ||
      normalized.contains('timed out') ||
      normalized.contains('timedout') ||
      normalized.contains('timed_out')) {
    return TransferOutcome.timedOut;
  }
  if (normalized.startsWith('reject') || normalized.startsWith('declin')) {
    return TransferOutcome.rejected;
  }
  if (normalized.startsWith('skip')) return TransferOutcome.skipped;
  if (normalized.startsWith('complet') ||
      normalized.startsWith('success') ||
      normalized == 'done' ||
      normalized == 'accepted' ||
      normalized.contains('saved')) {
    return TransferOutcome.completed;
  }
  if (normalized.startsWith('fail') ||
      normalized.startsWith('error') ||
      normalized.startsWith('no response') ||
      normalized.startsWith('rate limited')) {
    return TransferOutcome.failed;
  }
  return null;
}

/// The canonical token for [status], or [status] unchanged when it is not a
/// recognised terminal outcome (pending rows keep their original value).
String canonicalTransferStatus(String status) =>
    parseTransferOutcome(status)?.token ?? status;
