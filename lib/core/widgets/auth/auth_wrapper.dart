import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/shorebird/shorebird_service.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/feedback/app_loading.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';
import 'package:unishare_app/features/main/screens/main_screen.dart';

class AuthWrapper extends GetView<AuthService> {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final shorebird =
          Get.isRegistered<ShorebirdService>() ? ShorebirdService.to : null;

      if (shorebird != null) {
        if (shorebird.isReadyToRestart.value) {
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
                    const Text(
                        'A critical update was just installed. Please restart the application to apply it.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16)),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      onPressed: () => shorebird.restartApp(),
                      child: const Text('Close App'),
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
              message: 'Installing critical update...\nPlease wait.');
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

      if (controller.user != null) {
        return const MainScreen();
      }
      return const LoginScreen();
    });
  }
}

