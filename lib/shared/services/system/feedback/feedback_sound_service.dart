import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get_storage/get_storage.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:zap/shared/state/zap.dart';

enum SoundEvent {
  transferRequest('sfx/zap_request.wav'),
  transferCompleted('sfx/zap_success.wav'),
  transferFailed('sfx/zap_failure.wav');

  const SoundEvent(this.assetPath);
  final String assetPath;
}

/// Read-only view of the feedback switches the sound gate needs.
abstract class FeedbackPreferences {
  bool get soundsEnabled;
}

/// Persists the user's audio/haptic feedback choices.
class FeedbackSettingsState extends AppFeatureState
    implements FeedbackPreferences {
  static const _soundsPrefKey = 'zap_sfx_enabled';
  static const _hapticsPrefKey = 'zap_haptics_enabled';

  FeedbackSettingsState({GetStorage? storage}) : _box = storage ?? GetStorage();

  final GetStorage _box;
  bool _soundsEnabled = true;
  bool _hapticsEnabled = true;

  bool get soundsEnabled => _soundsEnabled;
  bool get hapticsEnabled => _hapticsEnabled;

  @override
  void onInit() {
    super.onInit();
    final savedSounds = _box.read<bool>(_soundsPrefKey);
    if (savedSounds != null) _soundsEnabled = savedSounds;
    final savedHaptics = _box.read<bool>(_hapticsPrefKey);
    if (savedHaptics != null) _hapticsEnabled = savedHaptics;
    update();
  }

  Future<void> setSoundsEnabled(bool value) async {
    if (_soundsEnabled == value) return;
    _soundsEnabled = value;
    update();
    await _box.write(_soundsPrefKey, value);
  }

  Future<void> setHapticsEnabled(bool value) async {
    if (_hapticsEnabled == value) return;
    _hapticsEnabled = value;
    update();
    await _box.write(_hapticsPrefKey, value);
  }
}

/// Plays short cues for meaningful outcomes: incoming transfer request,
/// transfer completed, transfer failed.
///
/// Gated by user settings, foreground state, test mode, and a per-event
/// debounce so bursts collapse into one cue.
class FeedbackSounds with WidgetsBindingObserver {
  FeedbackSounds({
    FeedbackPreferences? Function()? settingsResolver,
    SoundSink? soundSink,
    DateTime Function()? clock,
  })  : _settingsResolver = settingsResolver ?? _safeSettings,
        _sink = soundSink ?? _AudioPlayerSink(),
        _now = clock ?? DateTime.now;

  static FeedbackPreferences? _safeSettings() {
    try {
      return Zap.find<FeedbackSettingsState>();
    } catch (_) {
      return null;
    }
  }

  static FeedbackSounds? _instance;

  /// App-wide singleton. Binds lifecycle tracking on first use so cues
  /// stay silent while backgrounded; the OS notification covers those.
  static FeedbackSounds get instance {
    final existing = _instance;
    if (existing != null) return existing;
    final created = FeedbackSounds()
      .._lifecycle =
          WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed
      .._bindLifecycle();
    _instance = created;
    return created;
  }

  final FeedbackPreferences? Function() _settingsResolver;
  final SoundSink _sink;
  final DateTime Function() _now;
  final Map<SoundEvent, DateTime> _lastPlayed = {};
  AppLifecycleState _lifecycle = AppLifecycleState.resumed;
  bool _lifecycleBound = false;

  /// Minimum spacing between the same cue; collapses event storms.
  @visibleForTesting
  static const debounceInterval = Duration(milliseconds: 400);

  void _bindLifecycle() {
    if (_lifecycleBound) return;
    _lifecycleBound = true;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lifecycle = state;
  }

  @visibleForTesting
  void debugSetLifecycle(AppLifecycleState state) => _lifecycle = state;

  @visibleForTesting
  bool shouldPlay(SoundEvent event) {
    if (Zap.testMode) return false;
    if (_settingsResolver()?.soundsEnabled == false) return false;
    if (_lifecycle != AppLifecycleState.resumed) return false;
    final last = _lastPlayed[event];
    if (last != null && _now().difference(last) < debounceInterval) {
      return false;
    }
    return true;
  }

  void play(SoundEvent event) {
    if (!shouldPlay(event)) return;
    _lastPlayed[event] = _now();
    try {
      _sink.play(event.assetPath);
    } catch (_) {}
  }
}

abstract class SoundSink {
  void play(String assetPath);
}

class _AudioPlayerSink implements SoundSink {
  AudioPlayer? _player;

  @override
  void play(String assetPath) {
    final player = _player ??= AudioPlayer();
    player.setReleaseMode(ReleaseMode.stop).then((_) async {
      await player.stop();
      await player.play(AssetSource(assetPath), volume: 0.9);
    }).catchError((_) {});
  }
}
