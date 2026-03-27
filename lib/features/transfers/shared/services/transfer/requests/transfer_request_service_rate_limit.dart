part of 'transfer_request_service.dart';

extension TransferRequestServiceRateLimit on TransferRequestService {
  Duration? rateLimitRemaining(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);

    final cooldownUntil = _cooldownUntilMs[key];
    if (cooldownUntil != null) {
      if (cooldownUntil > now) {
        return Duration(milliseconds: cooldownUntil - now);
      }
      _cooldownUntilMs.remove(key);
    }

    _pruneOldEntries(key, now);
    final times = _recentRequestTimes[key];
    if (times == null ||
        times.length < TransferRequestService._clientRateLimitMax) {
      return null;
    }

    times.sort();
    final earliest = times.first;
    final remainingMs =
        TransferRequestService._clientRateLimitWindow.inMilliseconds -
            (now - earliest);
    if (remainingMs <= 0) return null;
    return Duration(milliseconds: remainingMs);
  }

  void recordRequestSent(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);
    _pruneOldEntries(key, now);
    final times = _recentRequestTimes.putIfAbsent(key, () => []);
    times.add(now);
    times.sort();
    if (times.length > TransferRequestService._clientRateLimitMax) {
      times.removeRange(
          0, times.length - TransferRequestService._clientRateLimitMax);
    }
  }

  void markRateLimited(String recipientUid) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final key = _rateLimitKey(recipientUid);
    _cooldownUntilMs[key] =
        now + TransferRequestService._clientRateLimitWindow.inMilliseconds;
  }

  String _rateLimitKey(String recipientUid) {
    final uid = _authService.currentUser?.uid ?? _rateLimitOwnerUid ?? 'anon';
    return '$uid:$recipientUid';
  }

  void _pruneOldEntries(String key, int now) {
    final times = _recentRequestTimes[key];
    if (times == null) return;
    times.removeWhere((timestamp) =>
        now - timestamp >
        TransferRequestService._clientRateLimitWindow.inMilliseconds);
    if (times.isEmpty) {
      _recentRequestTimes.remove(key);
    }
  }
}
