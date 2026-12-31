import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/widgets/feedback/launch_splash.dart';
import 'package:zap/shared/widgets/feedback/launch_splash_handoff.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/verify_email_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/auth/screens/auth_update_gate_screen.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';

bool _shellRouteRedirectInFlight = false;

class AuthWrapper extends ConsumerStatefulWidget {
  const AuthWrapper({super.key});

  @override
  ConsumerState<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends ConsumerState<AuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final screen = _screen();
      return LaunchSplashHandoff(
        showsSplash: screen is _StartupSplash,
        child: screen,
      );
    });
  }

  Widget _screen() {
    final controller = Zap.find<AuthService>();
    final appUpdate = ref.watch(appUpdateServiceProvider);
    final shorebird = CapabilityDetector.hasNativeUpdateSupport()
        ? ref.watch(shorebirdServiceProvider)
        : null;

    final mandatoryUpdateState = _mandatoryGateState(appUpdate);
    if (mandatoryUpdateState != null) {
      return AuthUpdateGateScreen(state: mandatoryUpdateState);
    }

    final onboarding = Zap.find<OnboardingService>();
    // A downloaded patch can report "restart required" a moment after
    // launch. Swapping onboarding for the restart gate then put "Restart
    // app" under the user's finger on Continue/Skip, closing the app. The
    // patch still applies on the next launch, so wait until onboarding is
    // done before offering the restart.
    final shorebirdRestartState = shorebird == null ||
            !shorebird.showRestartPrompt.value ||
            onboarding.shouldShow()
        ? null
        : _restartGateState(appUpdate, shorebird);
    if (shorebirdRestartState != null) {
      return AuthUpdateGateScreen(state: shorebirdRestartState);
    }

    if (!controller.isReady) {
      return const _StartupSplash(redirectToShell: false);
    }

    if (controller.needsEmailVerification) {
      return const VerifyEmailScreen();
    }

    if (onboarding.shouldShow()) {
      return const OnboardingScreen();
    }

    if (controller.hasVerifiedSession) {
      return const _StartupSplash(redirectToShell: true);
    }
    return const LoginScreen();
  }

  AuthUpdateGateState? _mandatoryGateState(AppUpdateService appUpdate) {
    return resolveAuthUpdateGateState(
      isVisible: appUpdate.showGate,
      isChecking:
          appUpdate.isChecking || !appUpdate.hasCompletedInitialCheck.value,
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
  }

  AuthUpdateGateState? _restartGateState(
      AppUpdateService appUpdate, ShorebirdService shorebird) {
    return resolveAuthUpdateGateState(
      isVisible: true,
      isChecking: false,
      isBlockingUpdate: false,
      currentVersionLabel: appUpdate.currentVersionLabel,
      title: AppCopy.text('ui24546606'),
      message: shorebird.nextPatchVersion.value > 0
          ? AppCopy.text(
              'ui98f5003c', [(shorebird.nextPatchVersion.value).toString()])
          : AppCopy.text('uic309c973'),
      primaryActionLabel: AppCopy.text('uiRestartApp'),
      canDismiss: true,
      primaryActionEnabled: true,
      onPrimaryAction: () {
        unawaited(shorebird.restartApp());
      },
      secondaryActionLabel: AppCopy.text('uif7f62b49'),
      onSecondaryAction: shorebird.dismissRestartPrompt,
    );
  }
}

/// The launch splash while auth restores the session, and while a signed-in
/// user is sent on to the app shell. One widget type for both, so the splash
/// keeps its state (and its colour easing) across the two.
class _StartupSplash extends StatelessWidget {
  const _StartupSplash({required this.redirectToShell});

  final bool redirectToShell;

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
    if (redirectToShell) _scheduleShellRedirect(context);
    return LaunchSplash(
      message: AppCopy.text(redirectToShell ? 'uibbcf88' : 'ui8dfd6c42'),
    );
  }

  void _scheduleShellRedirect(BuildContext context) {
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
  }
}
