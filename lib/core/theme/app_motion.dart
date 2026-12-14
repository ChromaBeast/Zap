import 'package:flutter/widgets.dart';

/// Shared spring-first motion presets for Zap UI.
class AppMotion {
  const AppMotion._();

  static const Duration instant = Duration(milliseconds: 100);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 220);
  static const Duration glacial = Duration(milliseconds: 800);

  static const Duration fast = quick;

  /// Ceiling for any one-off transition (a page, a card leaving, a success
  /// pulse). Slower reads as lag, so nothing that answers a tap runs longer.
  /// Endless loops (skeletons, shimmers) are not transitions and may be slower.
  static const Duration max = Duration(milliseconds: 300);

  /// Paging between full-screen steps, such as onboarding slides.
  static const Duration page = max;

  /// The sideways error shake in `AppShake`: three swings that settle.
  static const Duration shake = max;

  static const Duration discoveryDuration = max;
  static const Duration pulseDuration = Duration(milliseconds: 1400);
  static const Duration hoverDuration = Duration(milliseconds: 160);
  static const Duration transferDuration = max;
  static const Duration verificationDuration = max;

  static const Curve spring = Curves.easeOutCubic;
  static const Curve ease = Curves.easeInOutCubic;
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve decel = Curves.decelerate;
  static const Curve accel = Curves.easeIn;

  /// Strong ease-out for anything entering or leaving the screen. Flutter's
  /// built-in easings read as almost-linear at the 200ms durations above, so
  /// entrances get this instead of [easeOut].
  static const Curve emphasizedOut = Cubic(0.23, 1, 0.32, 1);

  /// Strong ease-in-out for elements moving or morphing in place.
  static const Curve emphasizedInOut = Cubic(0.77, 0, 0.175, 1);

  /// iOS-style curve for sheets and panels that slide along one axis.
  static const Curve sheet = Cubic(0.32, 0.72, 0, 1);

  static const SpringDescription cardSpring = SpringDescription(
    mass: 1,
    stiffness: 180,
    damping: 20,
  );
  static const SpringDescription listItemSpring = SpringDescription(
    mass: 1,
    stiffness: 300,
    damping: 28,
  );
  static const SpringDescription dialogSpring = SpringDescription(
    mass: 1,
    stiffness: 220,
    damping: 22,
  );

  /// Whether the platform has asked for reduced motion.
  ///
  /// Reduced motion means *fewer and gentler* animations, not none: opacity and
  /// colour transitions still explain what changed, so they stay. What goes is
  /// movement -- translation, parallax, scale, and anything that loops forever.
  /// Use [fadeFor] for the former and [moveFor] / [offsetFor] for the latter.
  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Duration for opacity- and colour-only transitions. Kept under reduced
  /// motion, just shortened, so a state change never hard-cuts.
  static Duration fadeFor(BuildContext context, Duration duration) =>
      isReduced(context) ? instant : duration;

  /// Duration for motion that translates, scales or rotates. Collapses to zero
  /// under reduced motion so the widget lands in its final position at once and
  /// the paired fade carries the transition.
  static Duration moveFor(BuildContext context, Duration duration) =>
      isReduced(context) ? Duration.zero : duration;

  /// Entrance travel, suppressed under reduced motion.
  static Offset offsetFor(BuildContext context, Offset offset) =>
      isReduced(context) ? Offset.zero : offset;

  /// Stagger delay, collapsed under reduced motion so grouped content arrives
  /// together instead of cascading.
  static Duration staggerFor(BuildContext context, Duration delay) =>
      isReduced(context) ? Duration.zero : delay;

  /// Runs [controller] as an endless loop, or parks it on a still frame at
  /// [restValue] when the platform asks for reduced motion. Call it from
  /// `didChangeDependencies` so the loop follows changes to the setting.
  static void loopUnlessReduced(
    BuildContext context,
    AnimationController controller, {
    bool reverse = false,
    double restValue = 0,
  }) {
    if (isReduced(context)) {
      if (controller.isAnimating) controller.stop();
      controller.value = restValue;
    } else if (!controller.isAnimating) {
      controller.repeat(reverse: reverse);
    }
  }
}
