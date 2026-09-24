part of 'auth_service.dart';

extension AuthServiceHandle on AuthService {
  Future<String?> currentAccountHandle() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    if (_handleCacheReady && _cachedHandleUserId == user.uid) {
      return _cachedHandle;
    }
    try {
      final profile = await _firestore.collection('users').doc(user.uid).get();
      final handle = profile.data()?['handle']?.toString().trim();
      _cachedHandleUserId = user.uid;
      _cachedHandle = handle == null || handle.isEmpty ? null : handle;
      _handleCacheReady = true;
      return _cachedHandle;
    } catch (error) {
      Zap.log('Could not load account handle: $error');
      return null;
    }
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
