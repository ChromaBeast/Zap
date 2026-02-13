import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:unishare_app/core/services/auth_service.dart';

class FakeAuthService extends GetxService implements AuthService {
  final Rxn<User> _user = Rxn<User>();
  final _isReady = true.obs;

  @override
  User? get user => _user.value;

  @override
  bool get isReady => _isReady.value;

  @override
  Stream<User?> get userChanges => _user.stream;

  @override
  User? get currentUser => _user.value;

  void setMockUser(User? u) {
    _user.value = u;
  }

  // Stub methods - override as needed in tests
  @override
  Future<User?> signInAnonymously() async => null;

  @override
  Future<User?> signInWithEmailAndPassword(String email, String password) async => null;

  @override
  Future<User?> createUserWithEmailAndPassword(String email, String password) async => null;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> updateDisplayName(String displayName) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
