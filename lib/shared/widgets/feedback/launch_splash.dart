import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Zap's launch splash as Flutter draws it.
///
/// The native launch screens (Android's launch theme and Android 12+ splash,
/// iOS LaunchScreen.storyboard, web/index.html) show the same picture: the
/// mark at [markSize], centred on [nativeBackground] for the device's
/// brightness. The first Flutter frame therefore matches the native screen
/// exactly. The background then eases to the app theme's own background,
/// which may differ (the app can be set to dark on a light device), so no
/// frame ever jumps colour. Nothing moves, so reduced motion only shortens
/// the colour change.
///
/// If startup is still running after [messageDelay], [message] fades in
/// under the mark so a slow start never looks frozen.
class LaunchSplash extends StatefulWidget {
  const LaunchSplash({super.key, required this.message});

  /// Read by screen readers at once, shown on screen after [messageDelay].
  final String message;

  static const double markSize = 128;

  /// The app's light and dark surfaces, as the native launch screens use
  /// them (android/app/src/main/res/values*/colors.xml, the iOS
  /// LaunchBackground image set, web/index.html).
  static const Color lightBackground = Color(0xFFFCF8FA);
  static const Color darkBackground = Color(0xFF131315);

  static const Duration messageDelay = Duration(milliseconds: 800);

  static Color nativeBackground(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  /// Decodes the mark into the image cache so the first frame can draw it,
  /// instead of drawing an empty frame while the image loads. Completes
  /// when the mark is ready or failed to load; it never throws.
  static Future<void> precache() {
    final completer = Completer<void>();
    final stream = const AssetImage(AssetDirectory.splashMark)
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

class _LaunchSplashState extends State<LaunchSplash> {
  Timer? _messageTimer;
  bool _showMessage = false;

  @override
  void initState() {
    super.initState();
    _messageTimer = Timer(LaunchSplash.messageDelay, () {
      if (mounted) setState(() => _showMessage = true);
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fade = AppMotion.fadeFor(context, AppMotion.slow);
    final appBackground = Theme.of(context).scaffoldBackgroundColor;
    return Semantics(
      liveRegion: true,
      label: widget.message,
      excludeSemantics: true,
      child: TweenAnimationBuilder<Color?>(
        // The begin colour only applies to the first frame.
        tween: ColorTween(
          begin: LaunchSplash.nativeBackground(
            MediaQuery.platformBrightnessOf(context),
          ),
          end: appBackground,
        ),
        duration: fade,
        curve: AppMotion.easeOut,
        builder: (context, color, child) =>
            ColoredBox(color: color ?? appBackground, child: child),
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                AssetDirectory.splashMark,
                width: LaunchSplash.markSize,
                height: LaunchSplash.markSize,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
              Padding(
                // Centres the message 24 dp below the mark.
                padding: const EdgeInsets.only(
                  top: LaunchSplash.markSize + 48,
                ),
                child: AnimatedOpacity(
                  opacity: _showMessage ? 1 : 0,
                  duration: fade,
                  child: Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppTokens.mutedTextFor(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hands off from the launch splash to the first real screen.
///
/// The screen that replaces the splash appears at once underneath it and the
/// splash fades out on top, so the hand-off never dips through a half-faded
/// frame. If a screen gives way to the splash again, the splash fades in on
/// top of it. Swaps between two non-splash screens are not animated.
class LaunchSplashHandoff extends StatelessWidget {
  const LaunchSplashHandoff({
    super.key,
    required this.showsSplash,
    required this.child,
  });

  /// Whether [child] is (or only shows) a [LaunchSplash].
  final bool showsSplash;
  final Widget child;

  static const _splashKey = ValueKey('launch-splash');
  static const _contentKey = ValueKey('launch-splash-content');
  static const _splashLayerKey = ValueKey('launch-splash-layer');

  /// AnimatedSwitcher wraps each layer in a [KeyedSubtree] of its own.
  static bool _isSplashLayer(Widget layer) => layer is KeyedSubtree
      ? _isSplashLayer(layer.child)
      : layer.key == _splashLayerKey;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.fadeFor(context, AppMotion.slow),
      switchInCurve: AppMotion.easeOut,
      switchOutCurve: AppMotion.easeOut,
      // The splash is always painted on top, whether it is fading out over
      // the next screen or (rarely) fading back in over the last one.
      layoutBuilder: (current, previous) {
        final layers = [if (current != null) current, ...previous];
        return Stack(
          alignment: Alignment.center,
          children: [
            ...layers.where((layer) => !_isSplashLayer(layer)),
            ...layers.where(_isSplashLayer),
          ],
        );
      },
      transitionBuilder: (child, animation) => child.key == _splashKey
          ? FadeTransition(
              key: _splashLayerKey,
              opacity: animation,
              child: child,
            )
          : child,
      child: KeyedSubtree(
        key: showsSplash ? _splashKey : _contentKey,
        child: child,
      ),
    );
  }
}
