import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/state/zap.dart';

/// Account handle operations shared by signup, the existing-account gate, and
/// profile settings.
abstract interface class AccountHandleOperations {
  Future<bool> isAvailable(String handle);
  Future<String> claim({
    required String handle,
    String? displayName,
    bool? handleSearchEnabled,
  });
  Future<String?> currentHandle();
}

class AccountHandleService implements AccountHandleOperations {
  AccountHandleService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseFunctions? _functions;

  static final RegExp _validHandle = RegExp(r'^[A-Za-z0-9_]{3,20}$');
  static final Map<String, ({bool available, DateTime expiresAt})>
      _availabilityCache = {};
  static final Map<String, Future<bool>> _availabilityInFlight = {};

  static bool isValid(String value) => _validHandle.hasMatch(value.trim());

  @override
  Future<bool> isAvailable(String handle) async {
    final normalized = handle.trim().toLowerCase();
    if (!isValid(normalized)) return false;

    final now = DateTime.now();
    final cached = _availabilityCache[normalized];
    if (cached != null && cached.expiresAt.isAfter(now)) {
      return cached.available;
    }

    final inFlight = _availabilityInFlight[normalized];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _checkAvailability(normalized);
    _availabilityInFlight[normalized] = future;
    try {
      final available = await future;
      _availabilityCache[normalized] = (
        available: available,
        expiresAt: DateTime.now().add(const Duration(seconds: 60)),
      );
      return available;
    } finally {
      _availabilityInFlight.remove(normalized);
    }
  }

  Future<bool> _checkAvailability(String normalized) async {
    final result = await zapInvokeFunction(
      _functions,
      'CheckHandleAvailability',
      {'handle': normalized},
    );
    return (result as Map?)?['available'] == true;
  }

  @override
  Future<String> claim({
    required String handle,
    String? displayName,
    bool? handleSearchEnabled,
  }) async {
    await ensureCallableAuthReady(auth: _auth);
    final result = await zapInvokeFunction(_functions, 'ClaimHandle', {
      'handle': handle.trim(),
      if (displayName != null && displayName.trim().isNotEmpty)
        'displayName': displayName.trim(),
      if (handleSearchEnabled != null)
        'handleSearchEnabled': handleSearchEnabled,
    });
    final claimed = (result as Map?)?['handle']?.toString();
    if (claimed == null || claimed.isEmpty) {
      throw StateError('The handle could not be claimed. Please try again.');
    }
    _availabilityCache[claimed.toLowerCase()] = (
      available: false,
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    if (Zap.isRegistered<AuthService>()) {
      Zap.find<AuthService>().rememberCurrentAccountHandle(claimed);
    }
    return claimed;
  }

  @override
  Future<String?> currentHandle() async {
    if (Zap.isRegistered<AuthService>()) {
      return Zap.find<AuthService>().currentAccountHandle();
    }
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _firestore.collection('users').doc(user.uid).get();
    final value = doc.data()?['handle']?.toString().trim();
    return value == null || value.isEmpty ? null : value;
  }
}
