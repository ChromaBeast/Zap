import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/screens/signup_screen.dart';
import 'package:zap/features/auth/screens/forgot_password_screen.dart';
import 'package:zap/features/auth/screens/verify_email_screen.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/screens/handle_setup_screen.dart';
import '../../../shared/responsive_screen_test_support.dart';

void main() {
  setUp(() {
    final auth = AuthService(
      auth: _FakeFirebaseAuth(),
      firestore: _FakeFirebaseFirestore(),
    );
    Zap.put<AuthService>(auth, permanent: true);
  });

  tearDown(() {
    Zap.reset();
  });

  for (final page in <Widget>[
    const LoginScreen(),
    SignupScreen(handleService: _FakeAccountHandleService()),
    const ForgotPasswordScreen(),
    const VerifyEmailScreen(),
    HandleSetupScreen(handleService: _FakeAccountHandleService()),
  ]) {
    testWidgets('${page.runtimeType} adapts to desktop sizes and text',
        (tester) async {
      await checkResponsiveScreen(tester,
          page: page, wrap: (child) => MaterialApp(home: child));
    });
  }

  group('Auth Screens Rendering', () {
    testWidgets('LoginScreen renders without overflow', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: LoginScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text("Let's Sign in"), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      // The apps always stay signed in; only the web offers Remember me.
      expect(find.text('Remember me'), findsNothing);
      expect(find.text('Sign in'), findsOneWidget);
      expect(find.text('Create account'), findsOneWidget);
    });

    testWidgets('SignupScreen renders without overflow', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: SignupScreen(handleService: _FakeAccountHandleService()),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Create account'), findsNWidgets(2)); // title & button
      expect(find.text('Full name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm password'), findsOneWidget);
      expect(
          find.text('I agree with the terms and conditions'), findsOneWidget);
    });

    testWidgets('ForgotPasswordScreen renders without overflow',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ForgotPasswordScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Reset password'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Send reset link'), findsOneWidget);
    });

    testWidgets('VerifyEmailScreen renders without overflow', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: VerifyEmailScreen(),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Verify your email'), findsOneWidget);
      expect(find.text('Check verification status'), findsOneWidget);
      expect(find.text('Resend email'), findsOneWidget);
      expect(find.text('Sign out'), findsOneWidget);
    });
  });
}

class _FakeFirebaseAuth extends Fake implements FirebaseAuth {
  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(null);

  @override
  Stream<User?> idTokenChanges() => Stream<User?>.value(null);

  @override
  User? get currentUser => null;
}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}

class _FakeAccountHandleService implements AccountHandleOperations {
  @override
  Future<bool> isAvailable(String handle) async => true;

  @override
  Future<String> claim({
    required String handle,
    String? displayName,
    bool? handleSearchEnabled,
  }) async =>
      handle;

  @override
  Future<String?> currentHandle() async => null;
}
