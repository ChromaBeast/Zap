import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/shared/widgets/feedback/launch_splash.dart';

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
