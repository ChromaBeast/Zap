/// Pre-send duration estimates.
///
/// The route is not known until a recipient is picked, and it changes the
/// answer by an order of magnitude, so callers show the span between the
/// local-network and internet cases rather than a single number.
class TransferTimeEstimate {
  /// Typical phone throughput over the same Wi-Fi (LAN direct, Wi-Fi 5).
  static const localBytesPerSecond = 24 * 1024 * 1024;

  /// Typical internet throughput: bounded by mobile upload or a TURN relay.
  static const internetBytesPerSecond = 2 * 1024 * 1024;

  /// `fast–slow`, or a single value when both round to the same label.
  static String rangeLabel(int totalBytes) {
    final fast = formatSeconds(_secondsAt(totalBytes, localBytesPerSecond));
    final slow = formatSeconds(_secondsAt(totalBytes, internetBytesPerSecond));
    return fast == slow ? fast : '$fast–$slow';
  }

  /// Compact enough for a one-line metric tile: seconds under a minute, then
  /// whole minutes (rounded up), then hours.
  static String formatSeconds(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = (seconds / 60).ceil();
    if (minutes < 60) return '${minutes}m';
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    return remainder == 0 ? '${hours}h' : '${hours}h ${remainder}m';
  }

  static int _secondsAt(int totalBytes, int bytesPerSecond) {
    final seconds = (totalBytes / bytesPerSecond).ceil();
    return seconds < 1 ? 1 : seconds;
  }
}
