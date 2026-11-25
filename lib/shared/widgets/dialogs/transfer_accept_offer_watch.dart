import 'dart:async';

import 'package:zap/shared/state/zap.dart';

/// Tracks whether an incoming offer is still on the table while the accept
/// dialog is open, so the dialog can close itself when it is not.
///
/// Pass [gone] as the dialog's `dismissWhen`, then call [dispose] once the
/// dialog returns; [isGone] tells a null decision caused by the sender apart
/// from the user declining.
class TransferOfferWatch {
  final Completer<void> _gone = Completer<void>();
  final List<void Function()> _cleanups = [];

  Future<void> get gone => _gone.future;
  bool get isGone => _gone.isCompleted;

  /// The sender cancelled or the offer expired.
  void markGone() {
    if (_gone.isCompleted) return;
    _gone.complete();
    dispose();
  }

  /// Marks the offer gone at [expiresAt] (ms since epoch), if one is given.
  void expireAt(int? expiresAtMs) {
    if (expiresAtMs == null || expiresAtMs <= 0) return;
    final remaining = DateTime.fromMillisecondsSinceEpoch(expiresAtMs)
        .difference(DateTime.now());
    final timer =
        Timer(remaining.isNegative ? Duration.zero : remaining, markGone);
    _cleanups.add(timer.cancel);
  }

  /// Marks the offer gone at the first event [isGoneEvent] accepts. A stream
  /// error leaves the offer open: failing to watch is not a cancellation.
  void watch<T>(Stream<T> events, bool Function(T event) isGoneEvent) {
    final subscription = events.listen(
      (event) {
        if (isGoneEvent(event)) markGone();
      },
      onError: (Object error) =>
          Zap.log('TransferOfferWatch: watch error: $error'),
    );
    _cleanups.add(() => unawaited(subscription.cancel()));
  }

  /// Like [watch] for add/remove-style listener APIs.
  void watchListener<T>({
    required void Function(void Function(T event) listener) add,
    required void Function(void Function(T event) listener) remove,
    required bool Function(T event) isGoneEvent,
  }) {
    void listener(T event) {
      if (isGoneEvent(event)) markGone();
    }

    add(listener);
    _cleanups.add(() => remove(listener));
  }

  /// Runs [cleanup] on [dispose], e.g. to clear a hook the caller set.
  void onDispose(void Function() cleanup) => _cleanups.add(cleanup);

  void dispose() {
    final cleanups = List.of(_cleanups);
    _cleanups.clear();
    for (final cleanup in cleanups) {
      cleanup();
    }
  }
}
