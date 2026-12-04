import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/screens/main_screen.dart';
import 'package:zap/features/app_shell/screens/notifications_screen.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/features/auth/screens/forgot_password_screen.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/signup_screen.dart';
import 'package:zap/features/auth/screens/handle_setup_screen.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/handle_claim_gate.dart';
import 'package:zap/features/auth/widgets/auth_wrapper.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/profile/screens/account_data_screen.dart';
import 'package:zap/features/profile/screens/profile_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/history/screens/file_preview_screen.dart';
import 'package:zap/features/transfers/history/screens/file_details_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/scan_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/state/zap.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  final authService = ref.read(authServiceProvider);
  return GoRouter(
    navigatorKey: appRootNavigatorKey,
    initialLocation: AppRoutes.root,
    refreshListenable: authService,
    observers: [
      if (Zap.isRegistered<AnalyticsService>() &&
          AnalyticsService.to.navigationObserver != null)
        AnalyticsService.to.navigationObserver!,
    ],
    redirect: (context, state) async {
      final matchedLocation = state.uri.path;

      if (!authService.isReady) {
        return null;
      }

      final hasSession = authService.hasVerifiedSession;
      final isAuthRoute = matchedLocation == AppRoutes.login ||
          matchedLocation == AppRoutes.signup ||
          matchedLocation == AppRoutes.forgotPassword;

      final isProtectedRoute = matchedLocation == AppRoutes.navigation ||
          matchedLocation == AppRoutes.history ||
          matchedLocation == AppRoutes.scanQr ||
          matchedLocation == AppRoutes.showQr ||
          matchedLocation == AppRoutes.fileSelection ||
          matchedLocation == AppRoutes.profile ||
          matchedLocation == AppRoutes.settings ||
          matchedLocation == AppRoutes.setupChecklist ||
          matchedLocation == AppRoutes.addFriend ||
          matchedLocation == AppRoutes.accountData ||
          matchedLocation == AppRoutes.handleSetup ||
          matchedLocation == AppRoutes.notifications ||
          matchedLocation == AppRoutes.filePreview ||
          matchedLocation == AppRoutes.fileDetails;

      if (!hasSession && isProtectedRoute) {
        return AppRoutes.login;
      }

      if (hasSession && matchedLocation != AppRoutes.handleSetup) {
        final handle = await authService.currentAccountHandle();
        if (accountNeedsHandleClaim(
          hasVerifiedSession: hasSession,
          handle: handle,
        )) {
          return AppRoutes.handleSetup;
        }
      }

      if (hasSession && (isAuthRoute || matchedLocation == AppRoutes.root)) {
        return AppRoutes.navigation;
      }

      final isKnownRoute = isAuthRoute ||
          isProtectedRoute ||
          matchedLocation == AppRoutes.root ||
          matchedLocation == AppRoutes.onboarding;
      if (!isKnownRoute) {
        return hasSession ? AppRoutes.navigation : AppRoutes.root;
      }

      return null;
    },
    onException: (context, state, router) {
      Zap.log('GoRouter exception for ${state.uri}: ${state.error}');
      final auth = ref.read(authServiceProvider);
      router
          .go(auth.hasVerifiedSession ? AppRoutes.navigation : AppRoutes.root);
    },
    routes: [
      _zapRoute(
        AppRoutes.root,
        const AuthWrapper(),
        transition: _ZapRouteTransition.fade,
      ),
      _zapRoute(
        AppRoutes.login,
        const LoginScreen(),
      ),
      _zapRoute(
        AppRoutes.signup,
        const SignupScreen(),
      ),
      _zapRoute(
        AppRoutes.handleSetup,
        const HandleSetupScreen(),
        transition: _ZapRouteTransition.fade,
      ),
      _zapRoute(
        AppRoutes.forgotPassword,
        const ForgotPasswordScreen(),
      ),
      _zapRoute(
        AppRoutes.onboarding,
        const OnboardingScreen(),
        transition: _ZapRouteTransition.fade,
      ),
      _boundRoute(
        AppRoutes.navigation,
        const MainScreen(),
        () => ref.read(appShellServicesProvider),
        transition: _ZapRouteTransition.fade,
      ),
      _boundRoute(
        AppRoutes.history,
        const HistoryScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.filePreview,
        const FilePreviewScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.fileDetails,
        const FileDetailsScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.scanQr,
        const ScanScreen(),
        () => ref.read(appShellServicesProvider),
        transition: _ZapRouteTransition.modal,
      ),
      _boundRoute(
        AppRoutes.showQr,
        const ShowQrScreen(),
        () => ref.read(appShellServicesProvider),
        transition: _ZapRouteTransition.modal,
      ),
      _boundRoute(
        AppRoutes.fileSelection,
        const FileSelectionScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.profile,
        const ProfileScreen(),
        () => ref.read(profileServicesProvider),
        transition: _ZapRouteTransition.modal,
      ),
      _boundRoute(
        AppRoutes.settings,
        const SettingsScreen(),
        () => ref.read(authenticatedSessionServicesProvider),
        transition: _ZapRouteTransition.modal,
      ),
      _boundRoute(
        AppRoutes.setupChecklist,
        const SetupChecklistScreen(),
        () => ref.read(authenticatedSessionServicesProvider),
      ),
      _boundRoute(
        AppRoutes.addFriend,
        const AddFriendScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.accountData,
        const AccountDataScreen(),
        () => ref.read(profileServicesProvider),
      ),
      _boundRoute(
        AppRoutes.notifications,
        const NotificationsScreen(),
        () => ref.read(appShellServicesProvider),
      ),
    ],
  );
}

GoRoute _boundRoute(
  String path,
  Widget child,
  VoidCallback bind, {
  _ZapRouteTransition transition = _ZapRouteTransition.push,
}) {
  return _zapRoute(
    path,
    child,
    bind: bind,
    transition: transition,
  );
}

GoRoute _zapRoute(
  String path,
  Widget child, {
  VoidCallback? bind,
  _ZapRouteTransition transition = _ZapRouteTransition.push,
}) {
  return GoRoute(
    path: path,
    pageBuilder: (_, state) {
      bind?.call();
      return CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: _transitionDuration(transition),
        reverseTransitionDuration: _transitionDuration(transition),
        child: child,
        transitionsBuilder: (
          context,
          animation,
          secondaryAnimation,
          child,
        ) {
          return _buildTransition(context, transition, animation, child);
        },
      );
    },
  );
}

enum _ZapRouteTransition { push, modal, fade }

Duration _transitionDuration(_ZapRouteTransition transition) {
  return switch (transition) {
    _ZapRouteTransition.fade => AppMotion.slow,
    _ZapRouteTransition.push || _ZapRouteTransition.modal => AppMotion.normal,
  };
}

Widget _buildTransition(
  BuildContext context,
  _ZapRouteTransition transition,
  Animation<double> animation,
  Widget child,
) {
  final curved = CurvedAnimation(
    parent: animation,
    curve: transition == _ZapRouteTransition.modal
        ? AppMotion.spring
        : AppMotion.ease,
    reverseCurve: AppMotion.ease,
  );

  return switch (transition) {
    _ZapRouteTransition.fade => FadeTransition(
        opacity: curved,
        child: child,
      ),
    // A pushed page comes in from the reading end, so from the left in RTL.
    _ZapRouteTransition.push => SlideTransition(
        textDirection: Directionality.maybeOf(context),
        position: Tween<Offset>(
          begin: const Offset(1, 0),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    _ZapRouteTransition.modal => SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
  };
}
