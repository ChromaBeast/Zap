import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/routes/app_shell_navigation.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';

void main() {
  tearDown(AppResources.reset);

  test('isAuthGateRoute treats root and empty route as the auth gate', () {
    expect(isAuthGateRoute(''), isTrue);
    expect(isAuthGateRoute(AppRoutes.root), isTrue);
    expect(isAuthGateRoute(AppRoutes.navigation), isFalse);
    expect(isAuthGateRoute(AppRoutes.profile), isFalse);
  });

  test('isMainShellVisible requires a verified session on the auth gate', () {
    AppResources.testMode = true;
    AppResources.put<AuthService>(
      _FakeAuthService(
        hasVerifiedSessionValue: false,
      ),
    );

    expect(isMainShellVisible(), isFalse);
  });

  test('settleIntoAuthenticatedShell is a no-op while already on the auth gate',
      () async {
    await settleIntoAuthenticatedShell();
  });
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({
    this.hasVerifiedSessionValue = false,
  }) : super(
          auth: _FakeFirebaseAuth(),
          firestore: _FakeFirebaseFirestore(),
        );

  final bool hasVerifiedSessionValue;

  @override
  bool get hasVerifiedSession => hasVerifiedSessionValue;

  @override
  // Intentionally avoids AuthService stream setup for this route-only fake.
  // ignore: must_call_super
  void onInit() {}
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}
