import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_color_schemes.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_system_bars.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Zap's launch splash as Flutter draws it.
///
/// The native launch screens (Android's launch theme and Android 12+ splash,
/// iOS LaunchScreen.storyboard, web/index.html) show the same picture: Zap's
/// lockup (the mark with the "Zap" wordmark under it) at [lockupSize],
/// centred on the brand colour for the device's brightness
/// ([nativeBackground]). The first Flutter frame therefore matches the native
/// screen exactly. From there the splash comes alive while Zap starts: every
/// [pulsePeriod] the lockup gives a small beat and signal rings spread out
/// from the mark, one every half period, like Nearby's discovery pulse.
/// Both start from rest, so the first frame is still the native picture.
/// Under reduced motion the splash stays still. A start that takes longer
/// than [pulseFor] stops pulsing and leaves the message to say Zap is
/// working. [LaunchSplashHandoff] then moves on to the first real screen.
///
/// If startup is still running after [messageDelay], [message] fades in
/// under the lockup so a slow start never looks frozen.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.message});

  /// Read by screen readers at once, shown on screen after [messageDelay].
  final String message;

  /// The lockup's square, wordmark included.
  static const double lockupSize = 192;

  /// The brand colours the native launch screens use
  /// (android/app/src/main/res/values*/colors.xml, the iOS LaunchBackground
  /// image set, web/index.html): Main blue on a light device, Dark navy on a
  /// dark one.
  static const Color lightBackground = AppGoldenPalette.main;
  static const Color darkBackground = AppGoldenPalette.dark;

  static const Duration messageDelay = Duration(milliseconds: 800);

  /// One beat of the lockup; a ring leaves the mark every half period.
  static const Duration pulsePeriod = AppMotion.pulseDuration;

  /// How long the splash pulses before it rests.
  static const Duration pulseFor = Duration(seconds: 12);

  /// Where the mark's centre sits in the lockup, from the lockup's centre
  /// (scripts/build_splash_assets.py: a 96 dp glyph, a 14 dp gap and a
  /// 27 dp wordmark, centred together in the 192 dp square).
  static const Offset markCentre = Offset(0, -20.5);

  /// A ring grows from just outside the mark to [ringEndRadius].
  static const double ringStartRadius = 56;
  static const double ringEndRadius = 150;

  /// The ring's opacity [age] (0 to 1) into its life: it rises over the
  /// first 12% from nothing, then fades away, so a ring never pops in.
  static double ringOpacity(double age) {
    if (age <= 0 || age >= 1) return 0;
    final rise = (age / 0.12).clamp(0.0, 1.0);
    final fall = 1 - age;
    return 0.32 * rise * fall * fall;
  }

  /// The lockup's scale [t] into a pulse period: a 3.5% beat over the first
  /// 300 ms, at rest otherwise.
  static double beatScale(Duration t) {
    const beat = 300;
    final ms = t.inMilliseconds % pulsePeriod.inMilliseconds;
    if (ms >= beat) return 1;
    return 1 + 0.035 * math.sin(math.pi * ms / beat);
  }

  static Color nativeBackground(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  /// The message's colour: the palette's ink on Main blue (5.0:1; white
  /// there is only 3.2:1) and white at 80% on navy (8.3:1).
  static Color messageColor(Brightness brightness) =>
      brightness == Brightness.dark
          ? const Color(0xCCFFFFFF)
          : AppGoldenPalette.ink;

  /// The lockup decoded at the size it is drawn, never at its full 768 px:
  /// the same key in [precache] and on screen, so the first frame finds it.
  static ImageProvider image(double devicePixelRatio) =>
      ResizeImage.resizeIfNeeded(
        (lockupSize * devicePixelRatio).round(),
        null,
        const AssetImage(AssetDirectory.splashLockup),
      );

  /// Decodes the lockup into the image cache so the first frame can draw it,
  /// instead of drawing an empty frame while the image loads. Completes
  /// when the lockup is ready or failed to load; it never throws.
  static Future<void> precache() {
    final completer = Completer<void>();
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    final stream = image(view?.devicePixelRatio ?? 1)
        .resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    void done() {
      stream.removeListener(listener);
      if (!completer.isCompleted) completer.complete();
    }

    listener = ImageStreamListener(
      (_, __) => done(),
      onError: (_, __) => done(),
    );
    stream.addListener(listener);
    return completer.future;
  }

  @override
  State<LaunchSplash> createState() => _LaunchSplashState();
}

class _LaunchSplashState extends State<LaunchSplash>
    with SingleTickerProviderStateMixin {
  Timer? _messageTimer;
  bool _showMessage = false;
  final ValueNotifier<Duration> _elapsed = ValueNotifier(Duration.zero);
  bool _rested = false;
  late final _ticker = createTicker(_onTick);

  void _onTick(Duration elapsed) {
    if (elapsed >= LaunchSplash.pulseFor) {
      _ticker.stop();
      _rested = true;
      _elapsed.value = Duration.zero;
    } else {
      _elapsed.value = elapsed;
    }
  }

  @override
  void initState() {
    super.initState();
    _messageTimer = Timer(LaunchSplash.messageDelay, () {
      if (mounted) setState(() => _showMessage = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Follows the reduced motion setting if it changes while showing.
    if (AppMotion.isReduced(context)) {
      if (_ticker.isActive) _ticker.stop();
      if (_elapsed.value != Duration.zero) _elapsed.value = Duration.zero;
    } else if (!_ticker.isActive && !_rested) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _ticker.dispose();
    _elapsed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.platformBrightnessOf(context);
    final background = LaunchSplash.nativeBackground(brightness);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Both brand colours are dark enough for white status bar icons.
      value: AppSystemBars.lightIcons,
      child: Semantics(
        liveRegion: true,
        label: widget.message,
        excludeSemantics: true,
        child: ColoredBox(
          color: background,
          child: SizedBox.expand(
            child: Stack(
              alignment: Alignment.center,
              children: [
                RepaintBoundary(
                  child: CustomPaint(
                    size: const Size.square(LaunchSplash.ringEndRadius * 2),
                    painter: _SignalRingsPainter(_elapsed),
                  ),
                ),
                ValueListenableBuilder<Duration>(
                  valueListenable: _elapsed,
                  builder: (context, elapsed, child) => Transform.scale(
                    scale: LaunchSplash.beatScale(elapsed),
                    // The beat grows from the mark, not the lockup's centre.
                    origin: LaunchSplash.markCentre,
                    child: child,
                  ),
                  child: Image(
                    image: LaunchSplash.image(
                      MediaQuery.devicePixelRatioOf(context),
                    ),
                    width: LaunchSplash.lockupSize,
                    height: LaunchSplash.lockupSize,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                  ),
                ),
                Padding(
                  // Centres the message 24 dp below the lockup's square.
                  padding: const EdgeInsets.only(
                    top: LaunchSplash.lockupSize + 48,
                  ),
                  child: AnimatedOpacity(
                    opacity: _showMessage ? 1 : 0,
                    duration: AppMotion.fadeFor(context, AppMotion.slow),
                    child: Text(
                      widget.message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LaunchSplash.messageColor(brightness),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The signal rings behind the lockup, centred on the mark.
class _SignalRingsPainter extends CustomPainter {
  _SignalRingsPainter(this.elapsed) : super(repaint: elapsed);

  final ValueNotifier<Duration> elapsed;

  @override
  void paint(Canvas canvas, Size size) {
    final now = elapsed.value.inMicroseconds;
    if (now == 0) return;
    final period = LaunchSplash.pulsePeriod.inMicroseconds;
    final gap = period ~/ 2;
    final centre = size.center(LaunchSplash.markCentre);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // Rings leave at 0, gap, 2 × gap…; each lives one period.
    for (var born = (now ~/ gap) * gap; born >= 0; born -= gap) {
      final age = (now - born) / period;
      if (age >= 1) break;
      final opacity = LaunchSplash.ringOpacity(age);
      if (opacity == 0) continue;
      final radius = LaunchSplash.ringStartRadius +
          (LaunchSplash.ringEndRadius - LaunchSplash.ringStartRadius) *
              Curves.easeOutCubic.transform(age);
      paint.color = Colors.white.withValues(alpha: opacity);
      canvas.drawCircle(centre, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_SignalRingsPainter oldDelegate) =>
      oldDelegate.elapsed != elapsed;
}

/// Hands off from the launch splash to the first real screen.
///
/// The screen that replaces the splash appears at once underneath it, settling
/// from [contentStartScale] to full size, while the splash grows towards
/// [splashEndScale] and fades out on top: the app seems to open up through
/// the brand colour. Everything grows from the centre, where the lockup is,
/// and takes [AppMotion.max]. Under reduced motion nothing scales and the
/// fade alone carries the hand-off, shortened as [AppMotion.fadeFor] does.
///
/// If a screen gives way to the splash again, the splash fades in on top of
/// it. Swaps between two non-splash screens are not animated.
class LaunchSplashHandoff extends StatelessWidget {
  const LaunchSplashHandoff({
    super.key,
    required this.showsSplash,
    required this.child,
  });

  /// Whether [child] is (or only shows) a [LaunchSplash].
  final bool showsSplash;
  final Widget child;

  static const double splashEndScale = 1.12;
  static const double contentStartScale = 0.96;

  static const _splashKey = ValueKey('launch-splash');
  static const _contentKey = ValueKey('launch-splash-content');
  static const _splashLayerKey = ValueKey('launch-splash-layer');
  static const _backdropKey = ValueKey('launch-splash-backdrop');

  /// AnimatedSwitcher wraps each layer in a [KeyedSubtree] of its own.
  static bool _isSplashLayer(Widget layer) => layer is KeyedSubtree
      ? _isSplashLayer(layer.child)
      : layer.key == _splashLayerKey;

  @override
  Widget build(BuildContext context) {
    final moves = !AppMotion.isReduced(context);
    return AnimatedSwitcher(
      duration: AppMotion.fadeFor(context, AppMotion.max),
      // The animation runs forwards for the layer coming in and backwards
      // for the one leaving, so both get a strong ease-out: quick to start,
      // gentle to land.
      switchInCurve: AppMotion.emphasizedOut,
      switchOutCurve: AppMotion.emphasizedOut.flipped,
      // The splash is always painted on top, whether it is leaving over the
      // next screen or (rarely) fading back in over the last one.
      layoutBuilder: (current, previous) {
        final layers = [if (current != null) current, ...previous];
        final splashLayers = layers.where(_isSplashLayer).toList();
        return Stack(
          alignment: Alignment.center,
          children: [
            // While the next screen is still settling to full size, the
            // strip around it shows the splash colour, never a bare window.
            if (splashLayers.isNotEmpty)
              Positioned.fill(
                key: _backdropKey,
                child: ColoredBox(
                  color: LaunchSplash.nativeBackground(
                    MediaQuery.platformBrightnessOf(context),
                  ),
                ),
              ),
            ...layers.where((layer) => !_isSplashLayer(layer)),
            ...splashLayers,
          ],
        );
      },
      // Scaling only plays on the way from the splash to a screen: the
      // splash grows as it leaves, the screen settles as it arrives. When a
      // screen gives way to the splash again, the splash simply fades in on
      // top and nothing scales. The layers keep the same widgets either way
      // (and under reduced motion), so nothing below is ever rebuilt.
      transitionBuilder: (child, animation) {
        if (child.key == _splashKey) {
          return FadeTransition(
            key: _splashLayerKey,
            opacity: animation,
            child: _ScaleWhile(
              animation: animation,
              enabled: moves,
              playsWhen: AnimationStatus.reverse,
              from: splashEndScale,
              child: child,
            ),
          );
        }
        return _ScaleWhile(
          animation: animation,
          enabled: moves,
          playsWhen: AnimationStatus.forward,
          from: contentStartScale,
          child: child,
        );
      },
      child: KeyedSubtree(
        key: showsSplash ? _splashKey : _contentKey,
        child: child,
      ),
    );
  }
}

/// Scales [child] from [from] (at animation value 0) to full size (at 1),
/// but only while [animation] runs in the [playsWhen] direction and
/// [enabled] is true; at full size otherwise. Always the same widget, so
/// toggling it never rebuilds [child].
class _ScaleWhile extends StatelessWidget {
  const _ScaleWhile({
    required this.animation,
    required this.enabled,
    required this.playsWhen,
    required this.from,
    required this.child,
  });

  final Animation<double> animation;
  final bool enabled;
  final AnimationStatus playsWhen;
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.scale(
        scale: enabled && animation.status == playsWhen
            ? from + (1 - from) * animation.value
            : 1,
        child: child,
      ),
      child: child,
    );
  }
}
