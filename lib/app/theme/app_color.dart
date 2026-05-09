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
        AppColor.blue =>
          'Electric cyan with hot magenta accents. Neon-bright on dark surfaces.',
        AppColor.indigo =>
          'Vibrant purple with cyan accents. Bold cyberpunk aesthetic.',
        AppColor.violet =>
          'Hot pink with bright orange accents. High-energy retro-futuristic vibe.',
      };

  Color get primaryColor => switch (this) {
        AppColor.blue => const Color(0xFF00D9FF),
        AppColor.indigo => const Color(0xFF7F00FF),
        AppColor.violet => const Color(0xFFFF0080),
      };

  Color get secondaryColor => switch (this) {
        AppColor.blue => const Color(0xFFFF006E),
        AppColor.indigo => const Color(0xFF00FFFF),
        AppColor.violet => const Color(0xFFFFA500),
      };
}
