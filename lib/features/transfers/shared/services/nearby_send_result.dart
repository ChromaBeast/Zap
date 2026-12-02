import 'dart:io' show SocketException;

enum NearbySendStatus {
  started,
  safeFailure,
  cancelled,
  rejected,
  partialFailure,
  failed,
}

/// Whether the original batch can safely be retried on another transport.
class NearbySendResult {
  const NearbySendResult(this.status,
      {this.detail, this.completedIds = const <String>{}});

  final NearbySendStatus status;
  final String? detail;

  /// Files the receiver fully received, so a caller can keep their outcome
  /// when the rest of the batch was cancelled.
  final Set<String> completedIds;
  bool get started => status == NearbySendStatus.started;
  bool get cancelled => status == NearbySendStatus.cancelled;
  bool get terminalFailure =>
      status != NearbySendStatus.started &&
      status != NearbySendStatus.safeFailure;
}

/// Tracks the irreversible boundary for one batch, including earlier files.
class NearbySendAttempt {
  bool _receiverAccepted = false;
  bool _payloadAttempted = false;
  NearbySendStatus? _interruption;
  final _completedIds = <String>{};

  void receiverAccepted() => _receiverAccepted = true;
  void payloadAttempted() => _payloadAttempted = true;
  void cancelled() => _interruption = NearbySendStatus.cancelled;
  void fileCompleted(String transferId) => _completedIds.add(transferId);

  NearbySendResult get completed => NearbySendResult(
        _interruption ?? NearbySendStatus.started,
        completedIds: Set.unmodifiable(_completedIds),
      );

  NearbySendResult failure(Object error, {bool uncertainRequest = false}) =>
      NearbySendResult(
        _interruption ??
            (_payloadAttempted
                ? NearbySendStatus.partialFailure
                : _receiverAccepted || uncertainRequest
                    ? NearbySendStatus.failed
                    : NearbySendStatus.safeFailure),
        detail: error.toString(),
      );
}

/// Carries lifecycle evidence through the compatible bool-based native API.
class NearbySendFailure implements Exception {
  const NearbySendFailure(this.result);
  final NearbySendResult result;
  @override
  String toString() => result.detail ?? 'Nearby send failed';
}

/// Only definite connect errors allow fallback while a request is outstanding.
/// Reset/closed sockets and timeouts can conceal a receiver decision.
bool isNearbyConnectionFailure(Object error) =>
    error is SocketException &&
    const {51, 61, 65, 101, 111, 113, 10051, 10061, 10065}
        .contains(error.osError?.errorCode);
