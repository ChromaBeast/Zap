import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/state/zap.dart';

class _RecordingSink implements SoundSink {
  final List<String> played = [];

  @override
  void play(String assetPath) => played.add(assetPath);
}

class _FixedPrefs implements FeedbackPreferences {
  _FixedPrefs(this.soundsEnabled);
  @override
  final bool soundsEnabled;
}

FeedbackSounds _service({
  bool soundsEnabled = true,
  AppLifecycleState lifecycle = AppLifecycleState.resumed,
  required _RecordingSink sink,
  DateTime Function()? clock,
}) {
  return FeedbackSounds(
    settingsResolver: () => _FixedPrefs(soundsEnabled),
    soundSink: sink,
    clock: clock,
  )..debugSetLifecycle(lifecycle);
}

void main() {
  setUp(() {
    Zap.testMode = false;
  });

  test('plays a cue when enabled, foregrounded, outside test mode', () {
    final sink = _RecordingSink();
    final svc = _service(sink: sink);

    svc.play(SoundEvent.transferCompleted);

    expect(sink.played, ['sfx/zap_success.wav']);
  });

  test('silenced when the user disables sound effects', () {
    final sink = _RecordingSink();
    final svc = _service(soundsEnabled: false, sink: sink);

    svc.play(SoundEvent.transferFailed);

    expect(sink.played, isEmpty);
  });

  test('silent while app is backgrounded', () {
    final sink = _RecordingSink();
    final svc = _service(
      sink: sink,
      lifecycle: AppLifecycleState.paused,
    );

    svc.play(SoundEvent.transferRequest);

    expect(sink.played, isEmpty);
  });

  test('debounces repeated identical cues within the interval', () {
    final sink = _RecordingSink();
    var now = DateTime(2026);
    final svc = _service(sink: sink, clock: () => now);

    svc.play(SoundEvent.transferCompleted);
    now = now.add(const Duration(milliseconds: 100));
    svc.play(SoundEvent.transferCompleted);
    now = now.add(const Duration(milliseconds: 500));
    svc.play(SoundEvent.transferCompleted);

    expect(sink.played.length, 2);
  });

  test('different events do not debounce each other', () {
    final sink = _RecordingSink();
    final svc = _service(sink: sink);

    svc.play(SoundEvent.transferCompleted);
    svc.play(SoundEvent.transferFailed);

    expect(sink.played.length, 2);
  });

  testWidgets('never plays in test mode even when everything allows it',
      (tester) async {
    Zap.testMode = true;
    addTearDown(() => Zap.testMode = false);
    final sink = _RecordingSink();
    final svc = _service(sink: sink);

    svc.play(SoundEvent.transferRequest);

    expect(sink.played, isEmpty);
  });
}
