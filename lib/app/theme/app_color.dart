import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum AppColor {
  blue,
  indigo,
  violet,
}

extension AppColorX on AppColor {
  String get label => switch (this) {
        AppColor.blue => AppCopy.text('ui2fce4529'),
        AppColor.indigo => AppCopy.text('uidb9cc3e'),
        AppColor.violet => AppCopy.text('uib6e9217c'),
      };

  String get description => switch (this) {
        AppColor.blue => AppCopy.text('ui7354314e'),
        AppColor.indigo => AppCopy.text('uif39caff4'),
        AppColor.violet => AppCopy.text('ui3c45c2e2'),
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
