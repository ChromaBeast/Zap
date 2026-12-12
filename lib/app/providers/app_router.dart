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
    redirect: (context, state) => redirectForLocation(
      state.uri.path,
      isReady: authService.isReady,
      hasVerifiedSession: () => authService.hasVerifiedSession,
      hasHandle: authService.currentAccountHasHandle,
    ),
    onException: (context, state, router) {
      Zap.log('GoRouter exception for ${state.uri}: ${state.error}');
      final auth = ref.read(authServiceProvider);
      router
          .go(auth.hasVerifiedSession ? AppRoutes.navigation : AppRoutes.root);
    },
    routes: _appRoutes(ref),
  );
}

const _authRoutes = {
  AppRoutes.login,
  AppRoutes.signup,
  AppRoutes.forgotPassword,
};

/// Routes that need a verified session.
const _protectedRoutes = {
  AppRoutes.navigation,
  AppRoutes.history,
  AppRoutes.scanQr,
  AppRoutes.showQr,
  AppRoutes.fileSelection,
  AppRoutes.profile,
  AppRoutes.settings,
  AppRoutes.setupChecklist,
  AppRoutes.addFriend,
  AppRoutes.accountData,
  AppRoutes.handleSetup,
  AppRoutes.notifications,
  AppRoutes.filePreview,
  AppRoutes.fileDetails,
};

/// Sends signed-out users to login, signed-in users past the auth screens and
/// through the handle gate, and unknown locations home. Null leaves the
/// navigation alone, as it does until auth has restored the session.
@visibleForTesting
Future<String?> redirectForLocation(
  String matchedLocation, {
  required bool isReady,
  required bool Function() hasVerifiedSession,
  required Future<bool?> Function() hasHandle,
}) async {
  if (!isReady) {
    return null;
  }

  final hasSession = hasVerifiedSession();
  final isAuthRoute = _authRoutes.contains(matchedLocation);
  final isProtectedRoute = _protectedRoutes.contains(matchedLocation);

  if (!hasSession && isProtectedRoute) {
    return AppRoutes.login;
  }

  if (hasSession) {
    final gate = handleGateAction(
      hasVerifiedSession: hasSession,
      hasHandle: await hasHandle(),
      onHandleSetup: matchedLocation == AppRoutes.handleSetup,
    ).route;
    if (gate != null) return gate;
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
}

List<GoRoute> _appRoutes(Ref ref) {
  // Each screen binds the services its feature needs as it is built.
  void shell() => ref.read(appShellServicesProvider);
  void profile() => ref.read(profileServicesProvider);
  void session() => ref.read(authenticatedSessionServicesProvider);

  return [
    _zapRoute(AppRoutes.root, const AuthWrapper(),
        transition: _ZapRouteTransition.fade),
    _zapRoute(AppRoutes.login, const LoginScreen()),
    _zapRoute(AppRoutes.signup, const SignupScreen()),
    _zapRoute(AppRoutes.handleSetup, const HandleSetupScreen(),
        transition: _ZapRouteTransition.fade),
    _zapRoute(AppRoutes.forgotPassword, const ForgotPasswordScreen()),
    _zapRoute(AppRoutes.onboarding, const OnboardingScreen(),
        transition: _ZapRouteTransition.fade),
    _boundRoute(AppRoutes.navigation, const MainScreen(), shell,
        transition: _ZapRouteTransition.fade),
    _boundRoute(AppRoutes.history, const HistoryScreen(), shell),
    _boundRoute(AppRoutes.filePreview, const FilePreviewScreen(), shell),
    _boundRoute(AppRoutes.fileDetails, const FileDetailsScreen(), shell),
    _boundRoute(AppRoutes.scanQr, const ScanScreen(), shell,
        transition: _ZapRouteTransition.modal),
    _boundRoute(AppRoutes.showQr, const ShowQrScreen(), shell,
        transition: _ZapRouteTransition.modal),
    _boundRoute(AppRoutes.fileSelection, const FileSelectionScreen(), shell),
    _boundRoute(AppRoutes.profile, const ProfileScreen(), profile,
        transition: _ZapRouteTransition.modal),
    _boundRoute(AppRoutes.settings, const SettingsScreen(), session,
        transition: _ZapRouteTransition.modal),
    _boundRoute(
        AppRoutes.setupChecklist, const SetupChecklistScreen(), session),
    _boundRoute(AppRoutes.addFriend, const AddFriendScreen(), shell),
    _boundRoute(AppRoutes.accountData, const AccountDataScreen(), profile),
    _boundRoute(AppRoutes.notifications, const NotificationsScreen(), shell),
  ];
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
    pageBuilder: (routeContext, state) {
      bind?.call();
      if (transition == _ZapRouteTransition.push) {
        return zapPushPage(routeContext, state.pageKey, child);
      }
      return _customPage(routeContext, state.pageKey, child, transition);
    },
  );
}

/// A push-style page. On Android it is a [MaterialPage], so the theme's
/// [PredictiveBackPageTransitionsBuilder] drives the transition and the
/// predictive-back gesture; a [CustomTransitionPage] would bypass both.
/// Elsewhere, and whenever motion is reduced, it keeps Zap's own slide/fade.
@visibleForTesting
Page<void> zapPushPage(BuildContext context, LocalKey key, Widget child) {
  final android = Theme.of(context).platform == TargetPlatform.android;
  if (android && !AppMotion.isReduced(context)) {
    return MaterialPage<void>(key: key, child: child);
  }
  return _customPage(context, key, child, _ZapRouteTransition.push);
}

Page<void> _customPage(
  BuildContext routeContext,
  LocalKey key,
  Widget child,
  _ZapRouteTransition transition,
) {
  return CustomTransitionPage<void>(
    key: key,
    transitionDuration: _transitionDuration(routeContext, transition),
    reverseTransitionDuration: _transitionDuration(routeContext, transition),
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
}

enum _ZapRouteTransition { push, modal, fade }

Duration _transitionDuration(
    BuildContext context, _ZapRouteTransition transition) {
  final base = switch (transition) {
    _ZapRouteTransition.fade => AppMotion.slow,
    _ZapRouteTransition.push || _ZapRouteTransition.modal => AppMotion.normal,
  };
  // Reduced motion: every transition becomes a short fade.
  return AppMotion.fadeFor(context, base);
}

Widget _buildTransition(
  BuildContext context,
  _ZapRouteTransition transition,
  Animation<double> animation,
  Widget child,
) {
  if (AppMotion.isReduced(context)) {
    return FadeTransition(opacity: animation, child: child);
  }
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
