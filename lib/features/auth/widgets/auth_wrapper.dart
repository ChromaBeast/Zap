import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_service.dart';
import 'package:unishare_app/shared/services/system/onboarding/onboarding_service.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/feedback/app_loading.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';
import 'package:unishare_app/features/auth/screens/verify_email_screen.dart';
import 'package:unishare_app/features/onboarding/screens/onboarding_screen.dart';

bool _shellRouteRedirectInFlight = false;

class AuthWrapper extends GetView<AuthService> {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final shorebird =
          Get.isRegistered<ShorebirdService>() ? ShorebirdService.to : null;

      if (shorebird != null) {
        if (shorebird.showRestartPrompt.value) {
          final nextPatch = shorebird.nextPatchVersion.value;
          final detail = nextPatch > 0
              ? 'Patch $nextPatch has been downloaded. Restart UniShare to finish applying the update.'
              : 'A new update has been downloaded. Restart UniShare to finish applying it.';
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.system_update,
                        size: 64, color: AppTheme.primaryColor),
                    const SizedBox(height: 24),
                    const Text('Update Installed',
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text(detail,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () async => shorebird.restartApp(),
                      child: const Text('Restart App'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: shorebird.dismissRestartPrompt,
                      child: const Text('Later'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (shorebird.isDownloading.value) {
          return const AppLoading(
              isFullScreen: true,
              message:
                  'Downloading update...\nShorebird does not expose patch size or progress yet.');
        }

        if (shorebird.isChecking.value) {
          return const AppLoading(
              isFullScreen: true, message: 'Checking for updates...');
        }
      }

      if (!controller.isReady) {
        return const AppLoading(
            isFullScreen: true, message: 'Starting UniShare...');
      }

      if (controller.needsEmailVerification) {
        return const VerifyEmailScreen();
      }

      final onboarding = Get.find<OnboardingService>();
      if (onboarding.shouldShow()) {
        return const OnboardingScreen();
      }

      if (controller.user != null) {
        return const _ShellRouteRedirect();
      }
      return const LoginScreen();
    });
  }
}

class _ShellRouteRedirect extends StatelessWidget {
  const _ShellRouteRedirect();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_shellRouteRedirectInFlight ||
          Get.currentRoute == AppRoutes.navigation) {
        return;
      }

      _shellRouteRedirectInFlight = true;
      unawaited(
        Future<void>(() async {
          try {
            await Get.offAllNamed(AppRoutes.navigation);
          } finally {
            _shellRouteRedirectInFlight = false;
          }
        }),
      );
    });

    return const AppLoading(
      isFullScreen: true,
      message: 'Opening UniShare...',
    );
  }
}
