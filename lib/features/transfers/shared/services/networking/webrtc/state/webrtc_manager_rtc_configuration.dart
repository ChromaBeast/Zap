part of '../webrtc_manager.dart';

mixin _WebRTCManagerRtcConfiguration {
  static const List<String> _defaultStunUrls = [
    'stun:stun.l.google.com:19302',
    'stun:stun1.l.google.com:19302',
    'stun:stun2.l.google.com:19302',
    'stun:stun.cloudflare.com:3478',
  ];
  static const List<String> _defaultTurnUrls = [
    'turn:turn.sheershjaiswal.in:3478?transport=udp',
    'turn:turn.sheershjaiswal.in:3478?transport=tcp',
    'turns:turn.sheershjaiswal.in:5349?transport=tcp',
  ];
  static const String _envTurnUrlsPrimary =
      String.fromEnvironment('UNISHARE_TURN_URLS', defaultValue: '');
  static const String _envTurnUrlsAsia =
      String.fromEnvironment('UNISHARE_TURN_URLS_ASIA', defaultValue: '');
  static const String _envTurnUrlsEurope =
      String.fromEnvironment('UNISHARE_TURN_URLS_EUROPE', defaultValue: '');
  static const String _envTurnUrlsAmericas =
      String.fromEnvironment('UNISHARE_TURN_URLS_AMERICAS', defaultValue: '');
  static const String _envTurnRegion =
      String.fromEnvironment('UNISHARE_TURN_REGION', defaultValue: '');
  static const String _turnUsername =
      String.fromEnvironment('UNISHARE_TURN_USERNAME', defaultValue: 'sheersh');
  static const String _turnCredential = String.fromEnvironment(
    'UNISHARE_TURN_CREDENTIAL',
    defaultValue: 'sheersh123',
  );
  static const String _turnConfigCollection = 'app_config';
  static const String _turnConfigDocument = 'webrtc_turn';
  static const Duration _turnConfigCacheTtl = Duration(minutes: 5);

  Future<void>? _turnConfigRefresh;
  DateTime? _lastTurnConfigFetchAt;
  List<String> _remotePrimaryTurnUrls = const [];
  List<String> _remoteAsiaTurnUrls = const [];
  List<String> _remoteEuropeTurnUrls = const [];
  List<String> _remoteAmericasTurnUrls = const [];
  String? _remoteTurnRegion;
  String? _remoteTurnUsername;
  String? _remoteTurnCredential;

  List<String> _parseIceUrlList(String raw) {
    return raw
        .split(RegExp(r'[\s,;]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  String? _readOptionalString(dynamic value) {
    if (value is! String) return null;
    final normalized = value.trim();
    return normalized.isEmpty ? null : normalized;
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
    _remoteTurnUsername = null;
    _remoteTurnCredential = null;
  }

  Future<void> _refreshTurnConfiguration({bool force = false}) async {
    final now = DateTime.now();
    if (!force) {
      final existingRefresh = _turnConfigRefresh;
      if (existingRefresh != null) {
        return existingRefresh;
      }
      final lastFetchAt = _lastTurnConfigFetchAt;
      if (lastFetchAt != null &&
          now.difference(lastFetchAt) < _turnConfigCacheTtl) {
        return;
      }
    }

    final refresh = () async {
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
        _remoteTurnUsername = _readOptionalString(data['username']);
        _remoteTurnCredential = _readOptionalString(data['credential']);
      } catch (e) {
        Get.log('WebRTC: Failed to refresh TURN configuration: $e');
      } finally {
        _lastTurnConfigFetchAt = DateTime.now();
        _turnConfigRefresh = null;
      }
    }();

    _turnConfigRefresh = refresh;
    return refresh;
  }

  String _resolveTurnRegion() {
    final remoteRegion = _remoteTurnRegion?.trim().toLowerCase() ?? '';
    if (remoteRegion.isNotEmpty) return remoteRegion;

    final configured = _envTurnRegion.trim().toLowerCase();
    if (configured.isNotEmpty) return configured;

    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    if (offsetHours >= 4) return 'asia';
    if (offsetHours >= -1) return 'europe';
    return 'americas';
  }

  List<String> _resolveRegionalTurnUrls() {
    final envPrimaryUrls = _parseIceUrlList(_envTurnUrlsPrimary);
    final fallbackUrls = _remotePrimaryTurnUrls.isNotEmpty
        ? _remotePrimaryTurnUrls
        : envPrimaryUrls.isEmpty
            ? _defaultTurnUrls
            : envPrimaryUrls;

    switch (_resolveTurnRegion()) {
      case 'asia':
        return _regionalTurnUrls(
          remoteUrls: _remoteAsiaTurnUrls,
          envRawUrls: _envTurnUrlsAsia,
          fallbackUrls: fallbackUrls,
        );
      case 'europe':
        return _regionalTurnUrls(
          remoteUrls: _remoteEuropeTurnUrls,
          envRawUrls: _envTurnUrlsEurope,
          fallbackUrls: fallbackUrls,
        );
      case 'americas':
        return _regionalTurnUrls(
          remoteUrls: _remoteAmericasTurnUrls,
          envRawUrls: _envTurnUrlsAmericas,
          fallbackUrls: fallbackUrls,
        );
      default:
        return fallbackUrls;
    }
  }

  String get _resolvedTurnUsername => _remoteTurnUsername ?? _turnUsername;

  String get _resolvedTurnCredential =>
      _remoteTurnCredential ?? _turnCredential;

  List<String> _prioritizeTurnUrls(
    List<String> urls, {
    required WebRTCConnectionProfile connectionProfile,
  }) {
    if (connectionProfile == WebRTCConnectionProfile.lanOptimized) {
      return const [];
    }

    final udp = <String>[];
    final tcp = <String>[];
    final tls = <String>[];
    final other = <String>[];

    for (final url in urls) {
      final normalized = url.toLowerCase();
      if (normalized.startsWith('turns:')) {
        tls.add(url);
      } else if (normalized.contains('transport=udp')) {
        udp.add(url);
      } else if (normalized.contains('transport=tcp')) {
        tcp.add(url);
      } else {
        other.add(url);
      }
    }

    return [...udp, ...tcp, ...tls, ...other];
  }

  int _iceCandidatePoolSizeFor(WebRTCConnectionProfile connectionProfile) {
    switch (connectionProfile) {
      case WebRTCConnectionProfile.lanOptimized:
        return 8;
      case WebRTCConnectionProfile.relayOptimized:
        return 2;
      case WebRTCConnectionProfile.balanced:
        return 4;
    }
  }

  Map<String, dynamic> _buildRtcConfiguration({
    WebRTCConnectionProfile connectionProfile =
        WebRTCConnectionProfile.balanced,
    bool forceRelay = false,
  }) {
    final iceServers = <Map<String, dynamic>>[
      ..._defaultStunUrls.map((url) => <String, dynamic>{'urls': url}),
    ];
    final turnUrls = _prioritizeTurnUrls(
      _resolveRegionalTurnUrls(),
      connectionProfile: connectionProfile,
    );
    if (turnUrls.isNotEmpty) {
      iceServers.add({
        'urls': turnUrls,
        'username': _resolvedTurnUsername,
        'credential': _resolvedTurnCredential,
      });
    }

    return {
      'iceServers': iceServers,
      'iceTransportPolicy': forceRelay ? 'relay' : 'all',
      'iceCandidatePoolSize': _iceCandidatePoolSizeFor(connectionProfile),
    };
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
