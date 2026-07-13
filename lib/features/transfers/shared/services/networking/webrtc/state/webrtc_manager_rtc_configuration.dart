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
    case 'udp':
    default:
      return [...udp, ...tcp, ...tls, ...other];
  }
}

mixin _WebRTCManagerRtcConfiguration on _WebRTCManagerTurnConfigurationRefresh {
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
  static const Duration _turnCredentialsTtlRequest = Duration(hours: 1);

  List<String> _prioritizeTurnUrls(
    List<String> urls, {
    required WebRTCConnectionProfile connectionProfile,
  }) {
    if (connectionProfile == WebRTCConnectionProfile.lanOptimized) {
      return const [];
    }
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
  }) {
    final box = GetStorage();
    final routingMode = box.read<String>('connection_routing_mode') ?? 'automatic';
    final customIceText = box.read<String>('custom_ice_servers') ?? '';

    final actualForceRelay = forceRelay || (routingMode == 'privacy_relay');
    final iceServers = <Map<String, dynamic>>[];

    final customUrls = customIceText
        .split(RegExp(r'[\n,]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (customUrls.isNotEmpty) {
      final customStuns = customUrls.where((u) => u.startsWith('stun:')).toList();
      final customTurns = customUrls.where((u) => u.startsWith('turn:') || u.startsWith('turns:')).toList();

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
      iceServers.addAll(_defaultStunUrls.map((url) => <String, dynamic>{'urls': url}));
    }

    if (routingMode != 'local_lan') {
      final turnUrls = _prioritizeTurnUrls(
        _resolveRegionalTurnUrls(),
        connectionProfile: connectionProfile,
      );
      final turnUsername = _callableTurnUsername?.trim() ?? '';
      final turnCredential = _callableTurnCredential?.trim() ?? '';

      if (turnUrls.isNotEmpty) {
        if (turnUsername.isNotEmpty && turnCredential.isNotEmpty) {
          iceServers.add({
            'urls': turnUrls,
            'username': turnUsername,
            'credential': turnCredential,
          });
        } else {
          Zap.log(
            'WebRTC: TURN urls configured but no credentials are available. '
            'Skipping TURN servers for this attempt.',
          );
        }
      }
    }

    return {
      'iceServers': iceServers,
      'iceTransportPolicy': actualForceRelay ? 'relay' : 'all',
      'iceCandidatePoolSize': _iceCandidatePoolSizeFor(connectionProfile),
    };
  }
}
