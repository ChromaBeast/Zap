import 'package:get/get.dart';
import 'package:unishare_app/features/auth/screens/login_screen.dart';
import 'package:unishare_app/features/auth/screens/signup_screen.dart';
import 'package:unishare_app/features/home/screens/home_screen.dart';
import 'package:unishare_app/features/home/bindings/home_binding.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/middleware/auth_middleware.dart';
import 'package:unishare_app/features/history/screens/history_screen.dart';
import 'package:unishare_app/features/qr_share/screens/scan_screen.dart';
import 'package:unishare_app/features/qr_share/screens/show_qr_screen.dart';

class AppPages {
  static const initial = AppRoutes.root;

  static final routes = [
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginScreen(),
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupScreen(),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeScreen(),
      binding: HomeBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.history,
      page: () => const HistoryScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.scanQr,
      page: () => const ScanScreen(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.showQr,
      page: () => const ShowQrScreen(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
