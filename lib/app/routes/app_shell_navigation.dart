import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/onboarding/onboarding_service.dart';

const _mainShellNavigationDedupeWindow = Duration(milliseconds: 900);
bool _mainShellNavigationInFlight = false;
DateTime? _lastMainShellNavigationAt;

bool isAuthGateRoute([String? route]) {
  final resolvedRoute = route ?? Get.currentRoute;
  return resolvedRoute.isEmpty || resolvedRoute == AppRoutes.root;
}

bool isMainShellVisible() {
  final route = Get.currentRoute;
  if (route == AppRoutes.navigation) {
    return true;
  }
  if (!isAuthGateRoute(route) || !Get.isRegistered<AuthService>()) {
    return false;
  }
  final authService = Get.find<AuthService>();
  final currentUser = authService.currentUser;
  if (currentUser == null) {
    return false;
  }
  if (Get.isRegistered<OnboardingService>()) {
    final onboarding = Get.find<OnboardingService>();
    if (onboarding.shouldShowForUser(currentUser.uid)) {
      return false;
    }
  }
  return true;
}

Future<void> ensureMainShellVisible() async {
  if (isMainShellVisible() ||
      isAuthGateRoute() ||
      _mainShellNavigationInFlight) {
    return;
  }

  final now = DateTime.now();
  final lastNavigationAt = _lastMainShellNavigationAt;
  if (lastNavigationAt != null &&
      now.difference(lastNavigationAt) < _mainShellNavigationDedupeWindow) {
    return;
  }

  _lastMainShellNavigationAt = now;
  _mainShellNavigationInFlight = true;
  try {
    await Get.offAllNamed(AppRoutes.root);
  } finally {
    _mainShellNavigationInFlight = false;
  }
}

Future<void> settleIntoAuthenticatedShell() async {
  if (isAuthGateRoute()) {
    return;
  }
  await ensureMainShellVisible();
}
