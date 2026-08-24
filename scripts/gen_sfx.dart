import 'dart:convert';
import 'dart:io';
import 'dart:math';

// Synthesizes the app's UI sound effects as small mono 16-bit WAVs.
// Outputs go to assets/sfx/ (in-app playback) and
// android/app/src/main/res/raw/ (Android notification channels).
const int sampleRate = 44100;

void main() {
  final sfxDir = Directory(r'C:\Projects\zap\assets\sfx');
  final rawDir = Directory(
    r'C:\Projects\zap\android\app\src\main\res\raw',
  );
  sfxDir.createSync(recursive: true);
  rawDir.createSync(recursive: true);

  write('zap_request', _request());
  write('zap_success', _success());
  write('zap_failure', _failure());
}

void write(String name, List<double> samples) {
  final bytes = _wavBytes(samples);
  for (final dir in [r'C:\Projects\zap\assets\sfx', r'C:\Projects\zap\android\app\src\main\res\raw']) {
    File('$dir/$name.wav').writeAsBytesSync(bytes);
  }
  stdout.writeln(
      '$name.wav  ${samples.length.toString().padLeft(6)} samples  '
      '${(bytes.length / 1024).toStringAsFixed(1)} KB');
}

// Soft two-blip rise: E5 then A5. "Someone wants to send you files."
List<double> _request() {
  final a = _blip(freq: 659.25, ms: 110, gain: 0.55);
  final gap = _silence(ms: 70);
  final b = _blip(freq: 880.0, ms: 150, gain: 0.62);
  return [...a, ...gap, ...b];
}

// Warm resolve: D5 -> G5 with soft harmonic bed. "Done, safely."
List<double> _success() {
  final a = _blip(freq: 587.33, ms: 160, gain: 0.50, harmonic: 0.28);
  final b = _blip(freq: 783.99, ms: 340, gain: 0.58, harmonic: 0.34,
      attackMs: 14, releaseMs: 260);
  return [...a, ..._silence(ms: 40), ...b];
}

// Low descend: A4 -> F4, darker timbre. "That didn't work."
List<double> _failure() {
  final a = _blip(freq: 440.0, ms: 150, gain: 0.42, harmonic: -0.18);
  final b = _blip(freq: 349.23, ms: 320, gain: 0.46, harmonic: -0.22,
      releaseMs: 240);
  return [...a, ..._silence(ms: 30), ...b];
}

List<double> _silence({required int ms}) =>
    List.filled((sampleRate * ms / 1000).round(), 0.0);

/// Sine blip with a gentle second harmonic and an exponential-decay envelope.
List<double> _blip({
  required double freq,
  required int ms,
  required double gain,
  double harmonic = 0.22,
  int attackMs = 8,
  int? releaseMs,
}) {
  final n = (sampleRate * ms / 1000).round();
  final rel = (releaseMs ?? (ms * 0.8)).clamp(20, ms).toDouble();
  final out = List<double>.filled(n, 0.0);
  for (var i = 0; i < n; i++) {
    final t = i / sampleRate;
    final env = _env(i, n, attackMs, rel);
    final wave = sin(2 * pi * freq * t) +
        harmonic * sin(2 * pi * freq * 2 * t + 0.6);
    out[i] = (gain * env * wave).clamp(-1.0, 1.0);
  }
  return out;
}

double _env(int i, int n, int attackMs, double releaseMs) {
  final attackN = sampleRate * attackMs / 1000;
  final releaseN = sampleRate * releaseMs / 1000;
  if (i < attackN) return i / attackN;
  final fromEnd = n - i;
  if (fromEnd < releaseN) {
    // Exponential-ish tail reads softer than linear fade.
    final x = fromEnd / releaseN;
    return x * x;
  }
  return pow((fromEnd / n).toDouble(), 0.35).toDouble();
}

List<int> _wavBytes(List<double> samples) {
  final data = BytesBuilder();
  for (final s in samples) {
    final v = (s * 32767).round().clamp(-32768, 32767);
    data.add([(v & 0xFF), ((v >> 8) & 0xFF)]);
  }
  final payload = data.takeBytes();
  final h = BytesBuilder();
  void str(String s) => h.add(utf8.encode(s));
  void u32(int v) => h.add([v & 0xFF, (v >> 8) & 0xFF, (v >> 16) & 0xFF, (v >> 24) & 0xFF]);
  void u16(int v) => h.add([v & 0xFF, (v >> 8) & 0xFF]);
  final byteLen = payload.length;
  str('RIFF'); u32(36 + byteLen); str('WAVE');
  str('fmt '); u32(16); u16(1); u16(1);
  u32(sampleRate); u32(sampleRate * 2); u16(2); u16(16);
  str('data'); u32(byteLen);
  return [...h.takeBytes(), ...payload];
}
