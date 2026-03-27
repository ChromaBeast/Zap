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

  List<String> _parseIceUrlList(String raw) {
    return raw
        .split(RegExp(r'[\s,;]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  String _resolveTurnRegion() {
    final configured = _envTurnRegion.trim().toLowerCase();
    if (configured.isNotEmpty) return configured;

    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    if (offsetHours >= 4) return 'asia';
    if (offsetHours >= -1) return 'europe';
    return 'americas';
  }

  List<String> _resolveRegionalTurnUrls() {
    final primaryUrls = _parseIceUrlList(_envTurnUrlsPrimary);
    final fallbackUrls = primaryUrls.isEmpty ? _defaultTurnUrls : primaryUrls;

    switch (_resolveTurnRegion()) {
      case 'asia':
        return _regionalTurnUrls(_envTurnUrlsAsia, fallbackUrls);
      case 'europe':
        return _regionalTurnUrls(_envTurnUrlsEurope, fallbackUrls);
      case 'americas':
        return _regionalTurnUrls(_envTurnUrlsAmericas, fallbackUrls);
      default:
        return fallbackUrls;
    }
  }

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
        'username': _turnUsername,
        'credential': _turnCredential,
      });
    }

    return {
      'iceServers': iceServers,
      'iceTransportPolicy': forceRelay ? 'relay' : 'all',
      'iceCandidatePoolSize': _iceCandidatePoolSizeFor(connectionProfile),
    };
  }

  List<String> _regionalTurnUrls(String raw, List<String> fallbackUrls) {
    final regionUrls = _parseIceUrlList(raw);
    return regionUrls.isEmpty ? fallbackUrls : regionUrls;
  }
}
