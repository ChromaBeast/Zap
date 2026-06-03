import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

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
        AppColor.blue => ZapTokens.signalBlue,
        AppColor.indigo => ZapTokens.signalPurple,
        AppColor.violet => ZapTokens.signalAmber,
      };

  Color get secondaryColor => switch (this) {
        AppColor.blue => ZapTokens.signalAmber,
        AppColor.indigo => ZapTokens.signalBlue,
        AppColor.violet => ZapTokens.signalGreen,
      };
}
