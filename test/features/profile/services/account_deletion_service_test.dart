import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';

class _User extends Fake implements User {
  _User({this.emailVerified = false});

  @override
  final bool emailVerified;
  @override
  bool get isAnonymous => false;
  int deleteCalls = 0;
  int reauthCalls = 0;

  @override
  Future<UserCredential> reauthenticateWithCredential(
      AuthCredential credential) async {
    reauthCalls += 1;
    return _Credential();
  }

  @override
  Future<String?> getIdToken([bool forceRefresh = false]) async => 'token';

  @override
  Future<void> reload() async {}

  @override
  Future<void> delete() async {
    deleteCalls += 1;
    throw FirebaseAuthException(code: 'user-not-found');
  }
}

class _Credential extends Fake implements UserCredential {}

class _Auth extends Fake implements FirebaseAuth {
  _Auth(this.currentUser);

  @override
  final User? currentUser;
}

class _AuthService extends Fake implements AuthService {
  int signOuts = 0;

  @override
  Future<void> signOut() async => signOuts += 1;
}

void main() {
  test('an unverified account is deleted on the server, then signed out',
      () async {
    final user = _User();
    final authService = _AuthService();
    var serverCalls = 0;
    final service = AccountDeletionService(
      auth: _Auth(user),
      authService: authService,
      deleteOnServer: () async => serverCalls += 1,
    );

    await service.deleteAccountWithReauth(email: 'a@b.co', password: 'pw');

    expect(user.reauthCalls, 1);
    expect(serverCalls, 1);
    // The server already removed the sign-in account.
    expect(user.deleteCalls, 0);
    expect(authService.signOuts, 1);
  });

  test('a failed server delete keeps the user signed in', () async {
    final authService = _AuthService();
    final service = AccountDeletionService(
      auth: _Auth(_User(emailVerified: true)),
      authService: authService,
      deleteOnServer: () async => throw StateError('internal'),
    );

    await expectLater(
      service.deleteAccountWithReauth(email: 'a@b.co', password: 'pw'),
      throwsStateError,
    );
    expect(authService.signOuts, 0);
  });
}
