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

  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
      {'urls': 'stun:stun.cloudflare.com:3478'},
      {
        'urls': [
          'turn:turn.sheershjaiswal.in:3478?transport=udp',
          'turn:turn.sheershjaiswal.in:3478?transport=tcp',
          'turns:turn.sheershjaiswal.in:5349?transport=tcp',
        ],
        'username': 'sheersh',
        'credential': 'sheersh123',
      },
    ],
    'iceTransportPolicy': 'all',
  };

  final RxString connectionState = ''.obs;
  final RxString iceConnectionState = ''.obs;
  final RxString iceGatheringState = ''.obs;
  final RxString dataChannelState = ''.obs;
  final RxString turnDiagnostics = ''.obs;
  final Rx<WebRTCConnectionRoute> activeConnectionRoute =
      WebRTCConnectionRoute.unknown.obs;
  final List<WebRTCDebugEvent> _debugEvents = [];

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
}
