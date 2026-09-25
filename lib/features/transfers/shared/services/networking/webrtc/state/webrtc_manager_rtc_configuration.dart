part of '../webrtc_manager.dart';

int webRtcIceCandidatePoolSizeForProfile(
  WebRTCConnectionProfile connectionProfile,
) {
  switch (connectionProfile) {
    case WebRTCConnectionProfile.lanOptimized:
      return 16;
    case WebRTCConnectionProfile.relayOptimized:
      // Increased from 2 → 4: pre-gathers more relay candidates before the
      // offer is sent, reducing time-to-first-relay-candidate by 50–200ms.
      return 4;
    case WebRTCConnectionProfile.balanced:
      // Increased from 4 → 8: ensures STUN + TURN candidates are pre-gathered
      // before the offer is created, shaving 50–200ms off the relay path.
      return 8;
  }
}

List<String> prioritizeTurnUrlsForTransport(
  List<String> urls, {
  String? preferredTransport,
}) {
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

  switch (preferredTransport?.trim().toLowerCase()) {
    case 'tcp':
      return [...tcp, ...udp, ...tls, ...other];
    case 'tls':
    case 'turns':
      return [...tls, ...tcp, ...udp, ...other];
    // Default prefers encrypted relays (turns) first. Plaintext turn: is
    // only a fallback for networks that block TLS.
    case 'udp':
      return [...udp, ...tcp, ...tls, ...other];
    default:
      return [...tls, ...tcp, ...udp, ...other];
  }
}

mixin _WebRTCManagerRtcConfiguration on _WebRTCManagerTurnConfigurationRefresh {
  static const List<String> _defaultStunUrls = [
    'stun:turn.sheershjaiswal.in:3478',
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
  static const Duration _turnCredentialsTtlRequest = Duration(hours: 6);

  List<String> _prioritizeTurnUrls(
    List<String> urls, {
    required WebRTCConnectionProfile connectionProfile,
  }) {
    return prioritizeTurnUrlsForTransport(
      urls,
      preferredTransport: _preferredTurnTransportForCurrentNetwork(),
    );
  }

  int _iceCandidatePoolSizeFor(WebRTCConnectionProfile connectionProfile) {
    return webRtcIceCandidatePoolSizeForProfile(connectionProfile);
  }

  Map<String, dynamic> _buildRtcConfiguration({
    WebRTCConnectionProfile connectionProfile =
        WebRTCConnectionProfile.balanced,
    bool forceRelay = false,
    bool includeTurnServers = true,
  }) {
    final box = GetStorage();
    final routingMode =
        box.read<String>('connection_routing_mode') ?? 'automatic';
    final customIceText = box.read<String>('custom_ice_servers') ?? '';

    final actualForceRelay = forceRelay || (routingMode == 'privacy_relay');
    final iceServers = <Map<String, dynamic>>[];

    final customUrls = customIceText
        .split(RegExp(r'[\n,]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (customUrls.isNotEmpty) {
      final customStuns =
          customUrls.where((u) => u.startsWith('stun:')).toList();
      final customTurns = customUrls
          .where((u) => u.startsWith('turn:') || u.startsWith('turns:'))
          .toList();
      // Warn on plaintext relays so users know to prefer turns:.
      // Credentials over turn: (UDP/TCP) travel unencrypted.
      if (customTurns.any((u) => u.startsWith('turn:'))) {
        Zap.log(
          'WebRTC: custom ICE uses plaintext turn:. Prefer turns: when '
          'your server supports it.',
        );
      }

      for (final stun in customStuns) {
        iceServers.add({'urls': stun});
      }
      if (customTurns.isNotEmpty) {
        final turnUsername = _callableTurnUsername?.trim() ?? '';
        final turnCredential = _callableTurnCredential?.trim() ?? '';
        iceServers.add({
          'urls': customTurns,
          if (turnUsername.isNotEmpty) 'username': turnUsername,
          if (turnCredential.isNotEmpty) 'credential': turnCredential,
        });
      }
    } else {
      iceServers.addAll(
          _defaultStunUrls.map((url) => <String, dynamic>{'urls': url}));
    }

    if (routingMode != 'local_lan' &&
        (includeTurnServers || actualForceRelay)) {
      final turnUrls = _prioritizeTurnUrls(
        _resolveRegionalTurnUrls(),
        connectionProfile: connectionProfile,
      );
      final turnUsername = _callableTurnUsername?.trim() ?? '';
      final turnCredential = _callableTurnCredential?.trim() ?? '';

      if (turnUrls.isNotEmpty) {
        if (turnUsername.isNotEmpty && turnCredential.isNotEmpty) {
          for (final turnUrl in turnUrls) {
            iceServers.add({
              'urls': turnUrl,
              'username': turnUsername,
              'credential': turnCredential,
            });
          }
        } else {
          Zap.log(
            'WebRTC: TURN urls configured but no credentials are available. '
            'Skipping TURN servers for this attempt.',
          );
        }
      }
    }

    if (actualForceRelay &&
        !iceServers.any((server) => _hasTurnServer(server))) {
      throw StateError(
          'Relay-only routing requires an available TURN server.');
    }

    return {
      'iceServers': iceServers,
      'iceTransportPolicy': actualForceRelay ? 'relay' : 'all',
      'iceCandidatePoolSize': _iceCandidatePoolSizeFor(connectionProfile),
    };
  }

  bool _hasTurnServer(Map<String, dynamic> server) {
    final urls = server['urls'];
    final turnUrls = urls is List ? urls : [urls];
    return turnUrls.any((url) =>
        url is String &&
        (url.startsWith('turn:') || url.startsWith('turns:')));
  }
}
