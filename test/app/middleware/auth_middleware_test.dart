import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/app/middleware/auth_middleware.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';

void main() {
  group('AuthMiddleware', () {
    tearDown(Get.reset);

    test('redirects to root while auth state is still loading', () {
      Get.put<AuthService>(_FakeAuthService(isReadyValue: false));

      final redirect = AuthMiddleware().redirect(AppRoutes.navigation);

      expect(redirect?.name, AppRoutes.root);
    });

    test('redirects unverified users back to the auth gate', () {
      Get.put<AuthService>(
        _FakeAuthService(
          isReadyValue: true,
          hasVerifiedSessionValue: false,
        ),
      );

      final redirect = AuthMiddleware().redirect(AppRoutes.friends);

      expect(redirect?.name, AppRoutes.root);
    });

    test('allows verified users through', () {
      Get.put<AuthService>(
        _FakeAuthService(
          isReadyValue: true,
          hasVerifiedSessionValue: true,
        ),
      );

      final redirect = AuthMiddleware().redirect(AppRoutes.navigation);

      expect(redirect, isNull);
    });
  });
}

class _FakeAuthService extends AuthService {
  _FakeAuthService({
    required this.isReadyValue,
    this.hasVerifiedSessionValue = false,
  }) : super(
          auth: _FakeFirebaseAuth(),
          firestore: _MockFirebaseFirestore(),
        );

  final bool isReadyValue;
  final bool hasVerifiedSessionValue;

  @override
  bool get isReady => isReadyValue;

  @override
  bool get hasVerifiedSession => hasVerifiedSessionValue;

  @override
  // Intentionally avoids AuthService stream setup for this route-only fake.
  // ignore: must_call_super
  void onInit() {}
}

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore {}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {}
