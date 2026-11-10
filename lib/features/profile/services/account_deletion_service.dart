import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';

class AccountDeletionService extends AppResource {
  AccountDeletionService({
    FirebaseFunctions? functions,
    FirebaseAuth? auth,
    AuthService? authService,
  })  : _functions = functions,
        _auth = auth ?? FirebaseAuth.instance,
        _authService = authService ?? Zap.find<AuthService>();

  /// Nullable so Windows can run without the cloud_functions plugin; when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final FirebaseAuth _auth;
  final AuthService _authService;

  Future<void> deleteAccountWithReauth({
    required String email,
    required String password,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user');
    }

    final credential =
        EmailAuthProvider.credential(email: email, password: password);
    await user.reauthenticateWithCredential(credential);
    await ensureCallableAuthReady(auth: _auth, requireVerifiedEmail: true);

    await zapInvokeFunction(
        _functions, 'account_delete_v1', <String, dynamic>{});

    await user.delete();
    await _authService.signOut();
  }
}
