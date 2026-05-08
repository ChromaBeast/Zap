import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class AuthMiddleware {
  const AuthMiddleware();

  RouteRedirect? redirect(String? route) {
    if (!AppResources.isRegistered<AuthService>()) {
      return const RouteRedirect(AppRoutes.root);
    }
    final auth = AppResources.find<AuthService>();
    if (!auth.isReady || !auth.hasVerifiedSession) {
      return const RouteRedirect(AppRoutes.root);
    }
    return null;
  }
}

class RouteRedirect {
  const RouteRedirect(this.name);

  final String name;
}
