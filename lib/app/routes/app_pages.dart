import 'package:zap/app/routes/app_routes.dart';

class AppPages {
  static const initial = AppRoutes.root;

  static const routes = [
    RouteInfo(AppRoutes.root),
    RouteInfo(AppRoutes.onboarding),
    RouteInfo(AppRoutes.login),
    RouteInfo(AppRoutes.signup),
    RouteInfo(AppRoutes.forgotPassword),
    RouteInfo(AppRoutes.navigation),
    RouteInfo(AppRoutes.history),
    RouteInfo(AppRoutes.scanQr),
    RouteInfo(AppRoutes.showQr),
    RouteInfo(AppRoutes.fileSelection),
    RouteInfo(AppRoutes.profile),
    RouteInfo(AppRoutes.settings),
    RouteInfo(AppRoutes.setupChecklist),
    RouteInfo(AppRoutes.friends),
    RouteInfo(AppRoutes.addFriend),
    RouteInfo(AppRoutes.globalSearch),
    RouteInfo(AppRoutes.accountData),
  ];
}

class RouteInfo {
  const RouteInfo(this.name);

  final String name;
}
