import 'webrtc_transfer_session.dart';

class WebRTCTransferSessionStore {
  final Map<String, WebRTCTransferSession> _sessions = {};
  final WebRTCTransferSession _ephemeralSession = WebRTCTransferSession();
  String? _currentSessionKey;

  WebRTCTransferSession get currentSession {
    final key = _currentSessionKey;
    if (key == null || key.isEmpty) return _ephemeralSession;
    return _sessions.putIfAbsent(key, WebRTCTransferSession.new);
  }

  String? get currentSessionKey => _currentSessionKey;
  Iterable<String> get sessionKeys => _sessions.keys;
  Iterable<MapEntry<String, WebRTCTransferSession>> get entries =>
      _sessions.entries;

  WebRTCTransferSession ensureSession(String sessionKey) {
    return _sessions.putIfAbsent(sessionKey, WebRTCTransferSession.new);
  }

  WebRTCTransferSession? sessionFor(String sessionKey) => _sessions[sessionKey];

  String? findSessionKey(
      bool Function(WebRTCTransferSession session) predicate) {
    for (final entry in _sessions.entries) {
      if (predicate(entry.value)) {
        return entry.key;
      }
    }
    return null;
  }

  WebRTCTransferSession switchToSession(String? sessionKey) {
    _currentSessionKey = sessionKey;
    return currentSession;
  }

  void removeSession(String sessionKey) {
    _sessions.remove(sessionKey);
    if (_currentSessionKey == sessionKey) {
      _currentSessionKey = null;
    }
  }

  void clear() {
    _sessions.clear();
    _currentSessionKey = null;
  }
}
