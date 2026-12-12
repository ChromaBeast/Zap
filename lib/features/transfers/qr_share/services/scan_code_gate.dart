/// What a scanned QR value is, judged by its scheme (case-insensitive).
enum ScannedCodeKind { connect, person, foreign }

ScannedCodeKind classifyScannedCode(String code) {
  final lower = code.trim().toLowerCase();
  if (lower.startsWith('zap://connect')) return ScannedCodeKind.connect;
  if (lower.startsWith('zap://person')) return ScannedCodeKind.person;
  return ScannedCodeKind.foreign;
}

/// Stops the camera's per-frame callback from re-processing a code that was
/// just rejected, so one bad QR yields one message instead of a toast storm.
///
/// After [reject], every code is ignored for [cooldown]; the rejected value
/// itself stays ignored for [sameCodeIgnore] while it is held in view.
class ScanCodeGate {
  ScanCodeGate({
    this.cooldown = const Duration(seconds: 2),
    this.sameCodeIgnore = const Duration(seconds: 8),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration cooldown;
  final Duration sameCodeIgnore;
  final DateTime Function() _clock;

  DateTime? _rejectedAt;
  String? _rejected;

  /// Whether [code] should be processed now.
  bool allows(String code) {
    final at = _rejectedAt;
    if (at == null) return true;
    final elapsed = _clock().difference(at);
    if (elapsed < cooldown) return false;
    return !(code == _rejected && elapsed < sameCodeIgnore);
  }

  void reject(String code) {
    _rejected = code;
    _rejectedAt = _clock();
  }
}
