part of '../webrtc_manager.dart';

mixin _WebRTCManagerTurnConfigurationRefresh {
  static const String _turnConfigCollection = 'app_config';
  static const String _turnConfigDocument = 'webrtc_turn';
  static const Duration _turnConfigCacheTtl = Duration(minutes: 5);
  static const Duration _turnCredentialRefreshWindow = Duration(minutes: 2);

  TurnCredentialsService? get _turnCredentialsService;
  set _turnCredentialsService(TurnCredentialsService? value);

  Future<void>? _turnConfigRefresh;
  DateTime? _lastTurnConfigFetchAt;
  List<String> _remotePrimaryTurnUrls = const [];
  List<String> _remoteAsiaTurnUrls = const [];
  List<String> _remoteEuropeTurnUrls = const [];
  List<String> _remoteAmericasTurnUrls = const [];
  String? _remoteTurnRegion;
  String? _callableTurnUsername;
  String? _callableTurnCredential;
  final Map<String, String> _preferredTurnTransportByNetworkHint = {};

  List<String> _parseIceUrlList(String raw) => raw
      .split(RegExp(r'[\s,;]+'))
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toList(growable: false);

  String? _readOptionalString(dynamic value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  List<String> _readIceUrlConfig(dynamic value) {
    if (value is String) {
      return _parseIceUrlList(value);
    }
    if (value is Iterable) {
      return value
          .whereType<String>()
          .map((item) => item.trim())
          .where((item) => item.isNotEmpty)
          .toList(growable: false);
    }
    return const [];
  }

  void _clearRemoteTurnConfiguration() {
    _remotePrimaryTurnUrls = const [];
    _remoteAsiaTurnUrls = const [];
    _remoteEuropeTurnUrls = const [];
    _remoteAmericasTurnUrls = const [];
    _remoteTurnRegion = null;
  }

  void _clearResolvedTurnCredentials() {
    _callableTurnUsername = null;
    _callableTurnCredential = null;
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

    final refreshRemoteConfig = force ||
        _lastTurnConfigFetchAt == null ||
        now.difference(_lastTurnConfigFetchAt!) >= _turnConfigCacheTtl;
    final refresh = () async {
      final sw = Stopwatch()..start();
      try {
        await Future.wait([
          if (refreshRemoteConfig) _refreshRemoteTurnConfiguration(),
          _refreshTurnCredentials(
            force: force || shouldRefreshCredentials,
          ),
        ]);
        Zap.log(
          'WebRTC: TURN configuration and credentials refreshed in ${sw.elapsedMilliseconds}ms '
          '(remoteConfigRefreshed: $refreshRemoteConfig, force: $force, credentialsForced: ${force || shouldRefreshCredentials})',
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

  Future<void> _refreshRemoteTurnConfiguration() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection(_turnConfigCollection)
          .doc(_turnConfigDocument)
          .get()
          .timeout(const Duration(seconds: 2));
      final data = snapshot.data();
      if (data == null) {
        _clearRemoteTurnConfiguration();
        return;
      }

      _remotePrimaryTurnUrls =
          _readIceUrlConfig(data['primaryUrls'] ?? data['urls']);
      _remoteAsiaTurnUrls = _readIceUrlConfig(data['asiaUrls']);
      _remoteEuropeTurnUrls = _readIceUrlConfig(data['europeUrls']);
      _remoteAmericasTurnUrls = _readIceUrlConfig(data['americasUrls']);
      _remoteTurnRegion = _readOptionalString(data['region']);
    } catch (error) {
      Zap.log('WebRTC: Failed to refresh TURN configuration: $error');
    }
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
    final remoteRegion = _remoteTurnRegion?.trim().toLowerCase() ?? '';
    if (remoteRegion.isNotEmpty) return remoteRegion;

    final configured =
        _WebRTCManagerRtcConfiguration._envTurnRegion.trim().toLowerCase();
    if (configured.isNotEmpty) return configured;

    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    if (offsetHours >= 4) return 'asia';
    if (offsetHours >= -1) return 'europe';
    return 'americas';
  }

  List<String> _resolveRegionalTurnUrls() {
    final envPrimaryUrls = _parseIceUrlList(
      _WebRTCManagerRtcConfiguration._envTurnUrlsPrimary,
    );
    final fallbackUrls = _remotePrimaryTurnUrls.isNotEmpty
        ? _remotePrimaryTurnUrls
        : envPrimaryUrls.isEmpty
            ? _WebRTCManagerRtcConfiguration._defaultTurnUrls
            : envPrimaryUrls;

    switch (_resolveTurnRegion()) {
      case 'asia':
        return _regionalTurnUrls(
          remoteUrls: _remoteAsiaTurnUrls,
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsAsia,
          fallbackUrls: fallbackUrls,
        );
      case 'europe':
        return _regionalTurnUrls(
          remoteUrls: _remoteEuropeTurnUrls,
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsEurope,
          fallbackUrls: fallbackUrls,
        );
      case 'americas':
        return _regionalTurnUrls(
          remoteUrls: _remoteAmericasTurnUrls,
          envRawUrls: _WebRTCManagerRtcConfiguration._envTurnUrlsAmericas,
          fallbackUrls: fallbackUrls,
        );
      default:
        return fallbackUrls;
    }
  }

  List<String> _regionalTurnUrls({
    required List<String> remoteUrls,
    required String envRawUrls,
    required List<String> fallbackUrls,
  }) {
    if (remoteUrls.isNotEmpty) return remoteUrls;

    final regionUrls = _parseIceUrlList(envRawUrls);
    return regionUrls.isEmpty ? fallbackUrls : regionUrls;
  }
}
