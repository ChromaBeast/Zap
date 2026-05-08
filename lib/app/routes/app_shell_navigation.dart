import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';

const _mainShellNavigationDedupeWindow = Duration(milliseconds: 900);
const _mainShellControllerWaitWindow = Duration(seconds: 2);
bool _mainShellNavigationInFlight = false;
DateTime? _lastMainShellNavigationAt;

bool isAuthGateRoute([String? route]) {
  final resolvedRoute = route ?? AppResources.currentRoute;
  return resolvedRoute.isEmpty || resolvedRoute == AppRoutes.root;
}

bool isMainShellVisible() {
  final route = AppResources.currentRoute;
  if (route == AppRoutes.navigation) {
    return true;
  }
  if (!isAuthGateRoute(route) || !AppResources.isRegistered<AuthService>()) {
    return false;
  }
  final authService = AppResources.find<AuthService>();
  if (!authService.hasVerifiedSession) {
    return false;
  }
  if (AppResources.isRegistered<OnboardingService>()) {
    final onboarding = AppResources.find<OnboardingService>();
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
    await AppResources.offAllNamed(AppRoutes.root);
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

  final controller = await _waitForMainShellState(timeout: timeout);
  if (controller == null) {
    return false;
  }

  controller.changeIndex(index);
  return true;
}

Future<MainShellState?> _waitForMainShellState({
  required Duration timeout,
}) async {
  if (AppResources.isRegistered<MainShellState>()) {
    return AppResources.find<MainShellState>();
  }
  final controller = await MainShellState.waitUntilReady(timeout);
  if (controller != null) return controller;
  if (AppResources.isRegistered<MainShellState>()) {
    return AppResources.find<MainShellState>();
  }
  return null;
}
