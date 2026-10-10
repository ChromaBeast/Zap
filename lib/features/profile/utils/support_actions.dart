import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/screens/privacy_policy_screen.dart';
import 'package:zap/core/widgets/app_toast.dart';

class SupportActions {
  SupportActions._();

  static const supportEmail = 'hello@sheershjaiswal.in';

  static void copySupportEmail() {
    unawaited(_copySupportEmail());
  }

  static Future<void> _copySupportEmail() async {
    await Clipboard.setData(
      const ClipboardData(text: supportEmail),
    );
    AppToast.success(AppCopy.text('uiff45ebb4'));
  }

  static void openPrivacyPolicy() {
    Zap.to<void>(() => const PrivacyPolicyScreen());
  }
}
