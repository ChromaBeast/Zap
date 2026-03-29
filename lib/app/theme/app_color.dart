import 'package:flutter/material.dart';

enum AppColor {
  blue,
  indigo,
  violet,
}

extension AppColorX on AppColor {
  String get label => switch (this) {
        AppColor.blue => 'Blue',
        AppColor.indigo => 'Indigo',
        AppColor.violet => 'Violet',
      };

  String get description => switch (this) {
        AppColor.blue => 'Keeps the existing UniShare blue.',
        AppColor.indigo => 'A deeper indigo for a sharper brand.',
        AppColor.violet => 'A richer violet with a premium feel.',
      };

  Color get primaryColor => switch (this) {
        AppColor.blue => const Color(0xFF135BEC),
        AppColor.indigo => const Color(0xFF4F46E5),
        AppColor.violet => const Color(0xFF7C3AED),
      };

  Color get secondaryColor => switch (this) {
        AppColor.blue => const Color(0xFF5C87F2),
        AppColor.indigo => const Color(0xFF818CF8),
        AppColor.violet => const Color(0xFFA855F7),
      };
}
