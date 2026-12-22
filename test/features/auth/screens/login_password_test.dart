import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/auth/screens/login_screen.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late _RecordingFirebaseAuth firebaseAuth;

  setUp(() {
    firebaseAuth = _RecordingFirebaseAuth();
    Zap.put<AuthService>(
      AuthService(auth: firebaseAuth, firestore: _FakeFirebaseFirestore()),
      permanent: true,
    );
  });

  tearDown(Zap.reset);

  testWidgets('sign-in sends the password exactly as typed', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(EditableText).at(0), ' me@zap.test ');
    await tester.enterText(find.byType(EditableText).at(1), ' pass word ');
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();

    expect(firebaseAuth.email, 'me@zap.test');
    expect(firebaseAuth.password, ' pass word ',
        reason: 'spaces at either end are part of the password');
  });
}

class _RecordingFirebaseAuth extends Fake implements FirebaseAuth {
  String? email;
  String? password;

  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(null);

  @override
  Stream<User?> idTokenChanges() => Stream<User?>.value(null);

  @override
  User? get currentUser => null;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    this.email = email;
    this.password = password;
    throw FirebaseAuthException(code: 'wrong-password');
  }
}

class _FakeFirebaseFirestore extends Fake implements FirebaseFirestore {}
