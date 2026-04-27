import 'package:get/get.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/signup_screen.dart';
import 'package:zap/features/auth/screens/forgot_password_screen.dart';
import 'package:zap/features/onboarding/screens/onboarding_screen.dart';

import 'package:zap/features/app_shell/screens/main_screen.dart';
import 'package:zap/features/app_shell/bindings/app_shell_binding.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/middleware/auth_middleware.dart';
import 'package:zap/features/auth/widgets/auth_wrapper.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/history/bindings/history_binding.dart';
import 'package:zap/features/transfers/qr_share/screens/scan_screen.dart';
import 'package:zap/features/transfers/qr_share/screens/show_qr_screen.dart';
import 'package:zap/features/transfers/file_selection/screens/file_selection_screen.dart';
import 'package:zap/features/profile/screens/profile_screen.dart';
import 'package:zap/features/profile/screens/settings_screen.dart';
import 'package:zap/features/profile/screens/setup_checklist_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/friends/bindings/friends_binding.dart';
import 'package:zap/features/profile/bindings/profile_binding.dart';
import 'package:zap/features/profile/bindings/settings_binding.dart';
import 'package:zap/features/app_shell/screens/global_search_screen.dart';
import 'package:zap/features/profile/screens/account_data_screen.dart';

class AppPages {
  static const initial = AppRoutes.root;

  static final routes = [
    GetPage(
      name: AppRoutes.root,
      page: () => const AuthWrapper(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordScreen(),
    ),
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingScreen(),
    ),
    GetPage(
      name: AppRoutes.navigation,
      page: () => const MainScreen(),
      binding: AppShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryScreen(),
      binding: HistoryBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.scanQr,
      page: () => const ScanScreen(),
      binding: AppShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.showQr,
      page: () => const ShowQrScreen(),
      binding: AppShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.fileSelection,
      page: () => const FileSelectionScreen(),
      binding: AppShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.profile,
      page: () => const ProfileScreen(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsScreen(),
      binding: SettingsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.setupChecklist,
      page: () => const SetupChecklistScreen(),
      binding: SettingsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.friends,
      page: () => const FriendsScreen(),
      binding: FriendsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.addFriend,
      page: () => const AddFriendScreen(),
      binding: FriendsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.globalSearch,
      page: () => const GlobalSearchScreen(),
      binding: AppShellBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.accountData,
      page: () => const AccountDataScreen(),
      binding: ProfileBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
