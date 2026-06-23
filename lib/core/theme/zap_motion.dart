import 'package:flutter/animation.dart';

/// Shared spring-first motion presets for Zap UI.
class ZapMotion {
  const ZapMotion._();

  static const Duration instant = Duration(milliseconds: 100);
  static const Duration quick = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 220);
  static const Duration glacial = Duration(milliseconds: 800);

  static const Duration fast = quick;
  static const Duration discoveryDuration = Duration(milliseconds: 560);
  static const Duration pulseDuration = Duration(milliseconds: 1400);
  static const Duration hoverDuration = Duration(milliseconds: 160);
  static const Duration transferDuration = Duration(milliseconds: 900);
  static const Duration verificationDuration = Duration(milliseconds: 650);

  static const Curve spring = Curves.easeOutCubic;
  static const Curve ease = Curves.easeInOutCubic;
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOutCubic;
  static const Curve decel = Curves.decelerate;
  static const Curve accel = Curves.easeIn;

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
}
