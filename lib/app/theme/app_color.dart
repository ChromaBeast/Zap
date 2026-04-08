import 'package:flutter/material.dart';

enum AppColor {
  blue,
  indigo,
  violet,
}

extension AppColorX on AppColor {
  String get label => switch (this) {
        AppColor.blue => 'Voltage',
        AppColor.indigo => 'Circuit',
        AppColor.violet => 'Afterburn',
      };

  String get description => switch (this) {
        AppColor.blue => 'Neon cyan with electric blue depth. This is the core Zap brand.',
        AppColor.indigo => 'A cooler orbital mix for darker, more technical demos.',
        AppColor.violet => 'A warmer bolt-forward palette for action-heavy moments.',
      };

  Color get primaryColor => switch (this) {
        AppColor.blue => const Color(0xFF1FE4FF),
        AppColor.indigo => const Color(0xFF2D7BFF),
        AppColor.violet => const Color(0xFFFF9F1C),
      };

  Color get secondaryColor => switch (this) {
        AppColor.blue => const Color(0xFF2B7FFF),
        AppColor.indigo => const Color(0xFF6D63FF),
        AppColor.violet => const Color(0xFFFF6D2D),
      };
}
