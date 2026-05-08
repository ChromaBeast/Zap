import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/screens/global_search_screen.dart';
import 'package:zap/features/app_shell/screens/main_screen.dart';
import 'package:zap/features/auth/screens/forgot_password_screen.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/signup_screen.dart';
import 'package:zap/features/auth/widgets/auth_wrapper.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';
import 'package:zap/features/profile/screens/account_data_screen.dart';
import 'package:zap/features/profile/screens/profile_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/scan_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:zap/shared/state/app_runtime.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    navigatorKey: appRootNavigatorKey,
    initialLocation: AppRoutes.root,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        builder: (_, __) => const AuthWrapper(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (_, __) => const SignupScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      _boundRoute(
        AppRoutes.navigation,
        const MainScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.history,
        const HistoryScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.scanQr,
        const ScanScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.showQr,
        const ShowQrScreen(),
        () => ref.read(appShellServicesProvider),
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
      ),
      _boundRoute(
        AppRoutes.settings,
        const SettingsScreen(),
        () => ref.read(authenticatedSessionServicesProvider),
      ),
      _boundRoute(
        AppRoutes.setupChecklist,
        const SetupChecklistScreen(),
        () => ref.read(authenticatedSessionServicesProvider),
      ),
      _boundRoute(
        AppRoutes.friends,
        const FriendsScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.addFriend,
        const AddFriendScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.globalSearch,
        const GlobalSearchScreen(),
        () => ref.read(appShellServicesProvider),
      ),
      _boundRoute(
        AppRoutes.accountData,
        const AccountDataScreen(),
        () => ref.read(profileServicesProvider),
      ),
    ],
  );
}

GoRoute _boundRoute(String path, Widget child, VoidCallback bind) {
  return GoRoute(
    path: path,
    builder: (_, __) {
      bind();
      return child;
    },
  );
}
