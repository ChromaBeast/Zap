part of '../webrtc_manager.dart';

mixin _WebRTCManagerTurnConfigurationRefresh {
  static const Duration _turnConfigCacheTtl = Duration(minutes: 30);
  static const Duration _turnCredentialRefreshWindow = Duration(minutes: 10);

  TurnCredentialsService? get _turnCredentialsService;
  set _turnCredentialsService(TurnCredentialsService? value);

  Future<void>? _turnConfigRefresh;
  DateTime? _lastTurnConfigFetchAt;
  
  // Stored credentials and URLs fetched from the Firebase Function
  String? _callableTurnUsername;
  String? _callableTurnCredential;
  List<String> _callableTurnUrls = const [];
  
  final Map<String, String> _preferredTurnTransportByNetworkHint = {};

  List<String> _parseIceUrlList(String raw) => raw
      .split(RegExp(r'[\s,;]+'))
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList(growable: false);

  void _clearResolvedTurnCredentials() {
    _callableTurnUsername = null;
    _callableTurnCredential = null;
    _callableTurnUrls = const [];
  }

  void forceInvalidateTurnCredentials() {
    _turnCredentialsService?.clearCache();
    _clearResolvedTurnCredentials();
    _lastTurnConfigFetchAt = null;
  }

  Future<void> _refreshTurnConfiguration({bool force = false}) async {
    final now = DateTime.now();
    _turnCredentialsService ??= TurnCredentialsService();
    final shouldRefreshCredentials =
        _turnCredentialsService!.cachedCredentialsExpireWithin(
      _turnCredentialRefreshWindow,
    );
    if (!force) {
      final existingRefresh = _turnConfigRefresh;
      if (existingRefresh != null) {
        return existingRefresh;
      }

      final lastFetchAt = _lastTurnConfigFetchAt;
      if (lastFetchAt != null &&
          now.difference(lastFetchAt) < _turnConfigCacheTtl &&
          !shouldRefreshCredentials) {
        return;
      }
    }

    final refresh = () async {
      final sw = Stopwatch()..start();
      try {
        // Only call the Firebase Function to get both credentials and URLs.
        // This avoids the Firestore lookup entirely, resolving the startup timeout.
        await _refreshTurnCredentials(
          force: force || shouldRefreshCredentials,
        );
        Zap.log(
          'WebRTC: TURN configuration and credentials refreshed in ${sw.elapsedMilliseconds}ms '
          '(force: $force, credentialsForced: ${force || shouldRefreshCredentials})',
        );
      } catch (e) {
        Zap.log('WebRTC: Error refreshing TURN configuration/credentials: $e');
        rethrow;
      } finally {
        _lastTurnConfigFetchAt = DateTime.now();
        _turnConfigRefresh = null;
      }
    }();

    _turnConfigRefresh = refresh;
    return refresh;
  }

  Future<void> _refreshTurnCredentials({bool force = false}) async {
    _turnCredentialsService ??= TurnCredentialsService();
    final credentials = await _turnCredentialsService!.getCredentials(
      force: force,
      ttl: _WebRTCManagerRtcConfiguration._turnCredentialsTtlRequest,
      refreshWindow: _turnCredentialRefreshWindow,
    );
    _callableTurnUsername = credentials?.username;
    _callableTurnCredential = credentials?.credential;
    _callableTurnUrls = credentials?.urls ?? const [];
  }

  String? _currentNetworkHintHash() {
    if (!Zap.isRegistered<DeviceService>()) return null;
    final networkHintHash = Zap.find<DeviceService>().currentNetworkHintHash;
    if (networkHintHash == null || networkHintHash.isEmpty) {
      return null;
    }
    return networkHintHash;
  }

  String? _preferredTurnTransportForCurrentNetwork() {
    final networkHintHash = _currentNetworkHintHash();
    if (networkHintHash == null) return null;
    return _preferredTurnTransportByNetworkHint[networkHintHash];
  }

  void _rememberPreferredTurnTransport(String? protocol) {
    final normalized = protocol?.trim().toLowerCase();
    final networkHintHash = _currentNetworkHintHash();
    if (normalized == null ||
        normalized.isEmpty ||
        networkHintHash == null ||
        normalized == 'unknown') {
      return;
    }
    _preferredTurnTransportByNetworkHint[networkHintHash] = normalized;
  }

  String _resolveTurnRegion() {
    final configured =
        _WebRTCManagerRtcConfiguration._envTurnRegion.trim().toLowerCase();
    if (configured.isNotEmpty) return configured;

    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    if (offsetHours >= 4) return 'asia';
    if (offsetHours >= -1) return 'europe';
    return 'americas';
  }

  List<String> _resolveRegionalTurnUrls() {
    // If the Firebase Function returned TURN URLs, prioritize them.
    if (_callableTurnUrls.isNotEmpty) {
      return _callableTurnUrls;
    }

    // Fallback to local default / environment variable URLs.
    final envPrimaryUrls = _parseIceUrlList(
      _WebRTCManagerRtcConfiguration._envTurnUrlsPrimary,
    );
    final fallbackUrls = envPrimaryUrls.isEmpty
        ? _WebRTCManagerRtcConfiguration._defaultTurnUrls
        : envPrimaryUrls;

    switch (_resolveTurnRegion()) {
      case 'asia':
        return _regionalTurnUrls(
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsAsia,
          fallbackUrls: fallbackUrls,
        );
      case 'europe':
        return _regionalTurnUrls(
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsEurope,
          fallbackUrls: fallbackUrls,
        );
      case 'americas':
        return _regionalTurnUrls(
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsAmericas,
          fallbackUrls: fallbackUrls,
        );
      default:
        return fallbackUrls;
    }
  }

  List<String> _regionalTurnUrls({
    required String envRawUrls,
    required List<String> fallbackUrls,
  }) {
    final regionUrls = _parseIceUrlList(envRawUrls);
    return regionUrls.isEmpty ? fallbackUrls : regionUrls;
  }
}
