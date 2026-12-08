part of 'auth_service.dart';

extension AuthServiceHandle on AuthService {
  /// The signed-in account's handle, or null when it has none or the lookup
  /// failed. Use [currentAccountHasHandle] to tell those two apart.
  Future<String?> currentAccountHandle() async {
    try {
      return await _loadCurrentAccountHandle();
    } catch (error) {
      Zap.log('Could not load account handle: $error');
      return null;
    }
  }

  /// Whether the signed-in account has a handle: null when there is no user
  /// or the lookup failed (offline with nothing cached, a denied read). The
  /// handle gate must not treat an unknown answer as a missing handle, or an
  /// existing account is sent to pick a new one.
  Future<bool?> currentAccountHasHandle() async {
    try {
      if (_auth.currentUser == null) return null;
      return await _loadCurrentAccountHandle() != null;
    } catch (error) {
      Zap.log('Could not load account handle: $error');
      return null;
    }
  }

  /// Throws when the profile cannot be read; failures are never cached.
  Future<String?> _loadCurrentAccountHandle() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    if (_handleCacheReady && _cachedHandleUserId == user.uid) {
      return _cachedHandle;
    }
    final profile = await _firestore.collection('users').doc(user.uid).get();
    final handle = profile.data()?['handle']?.toString().trim();
    _cachedHandleUserId = user.uid;
    _cachedHandle = handle == null || handle.isEmpty ? null : handle;
    _handleCacheReady = true;
    return _cachedHandle;
  }

  void rememberCurrentAccountHandle(String handle) {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    _cachedHandleUserId = userId;
    _cachedHandle = handle;
    _handleCacheReady = true;
  }

  void clearCurrentAccountHandleCache() {
    _cachedHandleUserId = null;
    _cachedHandle = null;
    _handleCacheReady = false;
  }
}
