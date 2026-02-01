import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mockito/mockito.dart';
import 'mocks.dart';

class FakeAuthService extends MockAuthService {
  final Rxn<User> _user = Rxn<User>();

  @override
  User? get user => _user.value;

  @override
  Stream<User?> get userChanges => _user.stream;

  void setMockUser(User? u) {
    _user.value = u;
  }
 
  // Allow stubbing other methods via Mockito (inherited)
}
