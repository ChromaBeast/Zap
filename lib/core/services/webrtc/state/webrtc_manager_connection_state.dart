part of '../webrtc_manager.dart';

mixin _WebRTCManagerConnectionState {
  WebRTCTransferSession get _session;
  WebRTCTransferSessionStore get _sessionStore;

  WebRTCSignalingService? _signaling;

  StreamSubscription? _networkSubscription;
  StreamSubscription? _authSub;
  final WebRTCTransferAdmissionPolicy _admissionPolicy =
      const MultiTransferAdmissionPolicy();
  final WebRTCTransferAdmissionRegistry _admissionRegistry =
      WebRTCTransferAdmissionRegistry();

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

  final RxString connectionState = ''.obs;
  final RxString iceConnectionState = ''.obs;
  final RxString iceGatheringState = ''.obs;
  final RxString dataChannelState = ''.obs;
  final RxString turnDiagnostics = ''.obs;
  final Rx<WebRTCConnectionRoute> activeConnectionRoute =
      WebRTCConnectionRoute.unknown.obs;
  final List<WebRTCDebugEvent> _debugEvents = [];
  bool? _peerConnectionSupportCache;
  Future<bool>? _peerConnectionSupportProbe;

  String? _myDeviceId;
  int _autoAcceptRemaining = 0;
  String? get _remoteDeviceId => _session.remoteDeviceId;
  set _remoteDeviceId(String? value) => _session.remoteDeviceId = value;

  RTCPeerConnection? get _peerConnection => _session.peerConnection;
  set _peerConnection(RTCPeerConnection? value) =>
      _session.peerConnection = value;

  RTCDataChannel? get _dataChannel => _session.dataChannel;
  set _dataChannel(RTCDataChannel? value) => _session.dataChannel = value;

  String? get _remoteUserId => _session.remoteUserId;
  set _remoteUserId(String? value) => _session.remoteUserId = value;

  String? get _remoteDisplayName => _session.remoteDisplayName;
  set _remoteDisplayName(String? value) => _session.remoteDisplayName = value;

  bool get _isInitiator => _session.isInitiator;
  set _isInitiator(bool value) => _session.isInitiator = value;

  bool get _allowPrivateHostCandidates => _session.allowPrivateHostCandidates;
  set _allowPrivateHostCandidates(bool value) =>
      _session.allowPrivateHostCandidates = value;

  String? get _activeTransferSessionId => _session.activeTransferSessionId;
  set _activeTransferSessionId(String? value) {
    final session = _sessionStore.switchToSession(value);
    session.activeTransferSessionId = value;
  }

  String? get _lastSelectedIcePairLogKey => _session.lastSelectedIcePairLogKey;
  set _lastSelectedIcePairLogKey(String? value) =>
      _session.lastSelectedIcePairLogKey = value;

  RTCDataChannelState? get currentDataChannelState => _dataChannel?.state;
  List<WebRTCDebugEvent> get debugEvents => List.unmodifiable(_debugEvents);
  Iterable<WebRTCTransferAdmission> get activeTransferAdmissions =>
      _admissionRegistry.admissions;
  WebRTCTransferAdmission? get activeTransferAdmission =>
      _admissionRegistry.primaryAdmission;
  bool get hasActiveTransferAdmission => _admissionRegistry.isNotEmpty;
  String? get activeTransferSlot => activeTransferAdmission?.context;
  WebRTCConnectionRoute get currentConnectionRoute =>
      activeConnectionRoute.value;
  String get currentTurnDiagnostics => turnDiagnostics.value;

  List<String> _parseIceUrlList(String raw) {
    return raw
        .split(RegExp(r'[\s,;]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  String _resolveTurnRegion() {
    final configured = _envTurnRegion.trim().toLowerCase();
    if (configured.isNotEmpty) {
      return configured;
    }

    final offsetHours = DateTime.now().timeZoneOffset.inHours;
    if (offsetHours >= 4) return 'asia';
    if (offsetHours >= -1) return 'europe';
    return 'americas';
  }

  List<String> _resolveRegionalTurnUrls() {
    final primaryUrls = _parseIceUrlList(_envTurnUrlsPrimary);
    final fallbackUrls = primaryUrls.isEmpty ? _defaultTurnUrls : primaryUrls;
    final region = _resolveTurnRegion();

    List<String> regionUrls;
    switch (region) {
      case 'asia':
        regionUrls = _parseIceUrlList(_envTurnUrlsAsia);
        break;
      case 'europe':
        regionUrls = _parseIceUrlList(_envTurnUrlsEurope);
        break;
      case 'americas':
        regionUrls = _parseIceUrlList(_envTurnUrlsAmericas);
        break;
      default:
        regionUrls = const [];
        break;
    }

    return regionUrls.isEmpty ? fallbackUrls : regionUrls;
  }

  List<String> _prioritizeTurnUrls(
    List<String> urls, {
    required WebRTCConnectionProfile connectionProfile,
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

    switch (connectionProfile) {
      case WebRTCConnectionProfile.lanOptimized:
        return const [];
      case WebRTCConnectionProfile.relayOptimized:
        return [...udp, ...tcp, ...tls, ...other];
      case WebRTCConnectionProfile.balanced:
        return [...udp, ...tcp, ...tls, ...other];
    }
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
}
