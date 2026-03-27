import 'dart:async';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/profile/screens/privacy_policy_screen.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';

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
    AppToast.success('Support email copied');
  }

  static void openPrivacyPolicy() {
    Get.to<void>(() => const PrivacyPolicyScreen());
  }
}
