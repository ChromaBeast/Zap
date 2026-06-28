import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum AppColor {
  blue,
  indigo,
  violet,
}

extension AppColorX on AppColor {
  String get label => switch (this) {
        AppColor.blue => 'Signal',
        AppColor.indigo => 'Pulse',
        AppColor.violet => 'Bloom',
      };

  String get description => switch (this) {
        AppColor.blue => 'Electric blue with warm amber transfer accents.',
        AppColor.indigo => 'Purple social glow with blue connection accents.',
        AppColor.violet =>
          'Amber movement with living green completion accents.',
      };

  Color get primaryColor => switch (this) {
        AppColor.blue => AppTokens.signalBlue,
        AppColor.indigo => AppTokens.signalPurple,
        AppColor.violet => AppTokens.signalAmber,
      };

  Color get secondaryColor => switch (this) {
        AppColor.blue => AppTokens.signalAmber,
        AppColor.indigo => AppTokens.signalBlue,
        AppColor.violet => AppTokens.signalGreen,
      };
}
