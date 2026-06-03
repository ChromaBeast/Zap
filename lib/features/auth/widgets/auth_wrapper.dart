import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/widgets/feedback/app_loading.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/verify_email_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/auth/widgets/auth_update_gate_screen.dart';
import 'package:zap/features/auth/widgets/auth_update_gate_state.dart';

bool _shellRouteRedirectInFlight = false;

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final controller = Zap.find<AuthService>();
      final appUpdate =
          Zap.isRegistered<AppUpdateService>() ? AppUpdateService.to : null;
      final shorebird =
          Zap.isRegistered<ShorebirdService>() ? ShorebirdService.to : null;

      final mandatoryUpdateState = appUpdate == null
          ? null
          : resolveAuthUpdateGateState(
              isVisible: appUpdate.showGate,
              isChecking: appUpdate.isChecking ||
                  !appUpdate.hasCompletedInitialCheck.value,
              isBlockingUpdate: appUpdate.isBlockingUpdateRequired,
              currentVersionLabel: appUpdate.currentVersionLabel,
              title: appUpdate.title,
              message: appUpdate.message,
              primaryActionLabel: appUpdate.primaryActionLabel,
              canDismiss: false,
              primaryActionEnabled: appUpdate.primaryActionEnabled,
              onPrimaryAction: () {
                unawaited(appUpdate.runPrimaryAction());
              },
            );
      if (mandatoryUpdateState != null) {
        return AuthUpdateGateScreen(state: mandatoryUpdateState);
      }

      final shorebirdRestartState =
          shorebird == null || !shorebird.showRestartPrompt.value
              ? null
              : resolveAuthUpdateGateState(
                  isVisible: true,
                  isChecking: false,
                  isBlockingUpdate: false,
                  currentVersionLabel: appUpdate?.currentVersionLabel ?? '',
                  title: 'Update installed',
                  message: shorebird.nextPatchVersion.value > 0
                      ? 'Patch ${shorebird.nextPatchVersion.value} has been downloaded. Restart Zap to finish applying the update.'
                      : 'A new update has been downloaded. Restart Zap to finish applying it.',
                  primaryActionLabel: 'Restart app',
                  canDismiss: true,
                  primaryActionEnabled: true,
                  onPrimaryAction: () {
                    unawaited(shorebird.restartApp());
                  },
                  secondaryActionLabel: 'Later',
                  onSecondaryAction: shorebird.dismissRestartPrompt,
                );
      if (shorebirdRestartState != null) {
        return AuthUpdateGateScreen(state: shorebirdRestartState);
      }

      if (shorebird != null &&
          (shorebird.isDownloading.value || shorebird.isChecking.value)) {
        return AuthUpdateGateScreen(
          state: AuthUpdateGateState(
            isBlockingUpdate: false,
            isChecking: true,
            currentVersionLabel: appUpdate?.currentVersionLabel ?? '',
            title: shorebird.isDownloading.value
                ? 'Downloading update'
                : 'Checking for updates',
            message: shorebird.isDownloading.value
                ? 'The latest Zap patch is downloading in the background.'
                : 'Please wait while Zap checks for the latest Shorebird patch.',
            primaryActionLabel: shorebird.isDownloading.value
                ? 'Downloading...'
                : 'Checking...',
            canDismiss: false,
            primaryActionEnabled: false,
            onPrimaryAction: () {},
          ),
        );
      }

      if (!controller.isReady) {
        return const AppLoading(
          isFullScreen: true,
          message: 'Starting Zap...',
        );
      }

      if (controller.needsEmailVerification) {
        return const VerifyEmailScreen();
      }

      final onboarding = Zap.find<OnboardingService>();
      if (onboarding.shouldShow()) {
        return const OnboardingScreen();
      }

      if (controller.hasVerifiedSession) {
        return const _ShellRouteRedirect();
      }
      return const LoginScreen();
    });
  }
}

class _ShellRouteRedirect extends StatelessWidget {
  const _ShellRouteRedirect();

  bool _ensureShellServicesReady(BuildContext context) {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      container.read(appShellServicesProvider);
      Zap.log('Auth lifecycle: app-shell services confirmed before redirect');
      return true;
    } catch (error) {
      Zap.log(
          'Auth lifecycle: app-shell bootstrap failed before redirect: $error');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_ensureShellServicesReady(context)) {
        return;
      }
      if (_shellRouteRedirectInFlight ||
          Zap.currentRoute == AppRoutes.navigation) {
        return;
      }

      _shellRouteRedirectInFlight = true;
      unawaited(
        Future<void>(() async {
          try {
            await Zap.offAllNamed(AppRoutes.navigation);
          } finally {
            _shellRouteRedirectInFlight = false;
          }
        }),
      );
    });

    return const AppLoading(
      isFullScreen: true,
      message: 'Opening Zap...',
    );
  }
}
