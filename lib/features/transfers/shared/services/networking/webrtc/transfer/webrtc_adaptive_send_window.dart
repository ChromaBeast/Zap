import 'dart:math' as math;

/// The sender's high-water mark for the data channel's send buffer, sized from
/// how fast that buffer actually drains.
///
/// A fixed mark is wrong at both ends. On a fast link the buffer empties before
/// the sender refills it and the link idles. On a slow relay megabytes sit
/// queued, so a cancel, a pause or the progress bar lags the wire by seconds.
/// The mark here tracks [targetQueueDelay] worth of measured drain rate,
/// clamped to [floor]..[ceiling], and moves at most a doubling or a halving per
/// sample so one noisy wait cannot swing it across its whole range.
class WebRTCAdaptiveSendWindow {
  WebRTCAdaptiveSendWindow({
    required this.floor,
    required this.ceiling,
    required int initial,
    this.targetQueueDelay = const Duration(milliseconds: 250),
  })  : assert(floor > 0 && floor <= ceiling),
        _highWaterMark = initial.clamp(floor, ceiling);

  final int floor;
  final int ceiling;
  final Duration targetQueueDelay;

  int _highWaterMark;
  double? _drainBytesPerSecond;

  /// Waits are timer- or event-driven, so anything shorter is clock noise; it
  /// would read as an absurd rate and pin the mark to the ceiling.
  static const _minSampleMicros = 1000;
  static const _sampleWeight = 0.4;

  int get highWaterMark => _highWaterMark;

  /// A quarter of the high mark, matching the fixed profiles this replaces:
  /// enough left queued to cover the refill while the sender wakes up.
  int get lowWaterMark => _highWaterMark ~/ 4;

  /// Smoothed drain rate, or null before the first sample.
  double? get drainBytesPerSecond => _drainBytesPerSecond;

  /// Records one wait: [drainedBytes] left the buffer over [elapsed].
  void recordDrain(int drainedBytes, Duration elapsed) {
    if (drainedBytes <= 0) return;
    final micros = math.max(elapsed.inMicroseconds, _minSampleMicros);
    final sample = drainedBytes * 1e6 / micros;
    final previous = _drainBytesPerSecond;
    final rate = previous == null
        ? sample
        : previous * (1 - _sampleWeight) + sample * _sampleWeight;
    _drainBytesPerSecond = rate;
    final target = (rate * targetQueueDelay.inMicroseconds / 1e6).round();
    _highWaterMark = target
        .clamp(_highWaterMark ~/ 2, _highWaterMark * 2)
        .clamp(floor, ceiling);
  }
}
