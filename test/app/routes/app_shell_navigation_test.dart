import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/app/routes/app_shell_navigation.dart';

void main() {
  test('isAuthGateRoute treats root and empty route as the auth gate', () {
    expect(isAuthGateRoute(''), isTrue);
    expect(isAuthGateRoute(AppRoutes.root), isTrue);
    expect(isAuthGateRoute(AppRoutes.navigation), isFalse);
    expect(isAuthGateRoute(AppRoutes.profile), isFalse);
  });

  test('settleIntoAuthenticatedShell is a no-op while already on the auth gate',
      () async {
    await settleIntoAuthenticatedShell();
  });
}
