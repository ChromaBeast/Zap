import 'package:zap/app/routes/app_routes.dart';

/// Central route constants for feature screens using the Zap design system.
///
/// Props: named route paths shared between navigation components and screens.
///
/// Example:
/// ```dart
/// Zap.toNamed(ZapRoutes.history);
/// ```
abstract class ZapRoutes {
  static const root = AppRoutes.root;
  static const login = AppRoutes.login;
  static const signup = AppRoutes.signup;
  static const forgotPassword = AppRoutes.forgotPassword;
  static const onboarding = AppRoutes.onboarding;
  static const navigation = AppRoutes.navigation;
  static const history = AppRoutes.history;
  static const scanQr = AppRoutes.scanQr;
  static const showQr = AppRoutes.showQr;
  static const fileSelection = AppRoutes.fileSelection;
  static const profile = AppRoutes.profile;
  static const settings = AppRoutes.settings;
  static const setupChecklist = AppRoutes.setupChecklist;
  static const addFriend = AppRoutes.addFriend;
  static const accountData = AppRoutes.accountData;
  static const notifications = AppRoutes.notifications;
  static const globalSearch = AppRoutes.globalSearch;
}
