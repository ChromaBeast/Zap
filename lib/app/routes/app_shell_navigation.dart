import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/app_shell/controllers/main_controller.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/onboarding/onboarding_service.dart';

const _mainShellNavigationDedupeWindow = Duration(milliseconds: 900);
const _mainShellControllerWaitWindow = Duration(seconds: 2);
const _mainShellControllerPollInterval = Duration(milliseconds: 100);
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
    if (onboarding.shouldShow()) {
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

Future<bool> focusMainShellTab(
  int index, {
  Duration timeout = _mainShellControllerWaitWindow,
}) async {
  await ensureMainShellVisible();

  final controller = await _waitForMainController(timeout: timeout);
  if (controller == null) {
    return false;
  }

  controller.changeIndex(index);
  return true;
}

Future<MainController?> _waitForMainController({
  required Duration timeout,
}) async {
  final deadline = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(deadline)) {
    if (Get.isRegistered<MainController>()) {
      return Get.find<MainController>();
    }
    await Future.delayed(_mainShellControllerPollInterval);
  }
  if (Get.isRegistered<MainController>()) {
    return Get.find<MainController>();
  }
  return null;
}
