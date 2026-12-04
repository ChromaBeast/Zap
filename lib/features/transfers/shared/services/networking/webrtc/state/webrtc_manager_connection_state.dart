part of '../webrtc_manager.dart';

mixin _WebRTCManagerConnectionState {
  static const int _defaultMaxConcurrentTransferSessions = 3;

  WebRTCTransferSession get _session;
  WebRTCTransferSessionStore get _sessionStore;

  WebRTCSignalingService? _signaling;

  StreamSubscription? _networkSubscription;
  StreamSubscription? _authSub;
  final WebRTCTransferAdmissionPolicy _admissionPolicy =
      const BoundedTransferAdmissionPolicy(
    maxActiveAdmissions: _defaultMaxConcurrentTransferSessions,
  );
  final WebRTCTransferAdmissionRegistry _admissionRegistry =
      WebRTCTransferAdmissionRegistry();

  final AppSignalString connectionState = ''.signal;
  final AppSignalString iceConnectionState = ''.signal;
  final AppSignalString iceGatheringState = ''.signal;
  final AppSignalString dataChannelState = ''.signal;
  final AppSignalString turnDiagnostics = ''.signal;
  final AppSignal<WebRTCConnectionRoute> activeConnectionRoute =
      WebRTCConnectionRoute.unknown.signal;
  final List<WebRTCDebugEvent> _debugEvents = [];
  bool? _peerConnectionSupportCache;
  Future<bool>? _peerConnectionSupportProbe;
  Future<void>? _preparedArtifactsWarmup;
  DateTime? _lastPreparedArtifactsWarmAt;
  RTCPeerConnection? _preparedPeerConnection;
  String? _preparedPeerConfiguration;
  Timer? _preparedPeerExpiry;
  bool _iceRestartInProgress = false;

  String? _myDeviceId;
  final _incomingApprovals = WebRTCIncomingApprovals();

  String? get _remoteDeviceId => _session.remoteDeviceId;

  RTCPeerConnection? get _peerConnection => _session.peerConnection;

  RTCDataChannel? get _dataChannel => _session.dataChannel;
  set _dataChannel(RTCDataChannel? value) => _session.dataChannel = value;

  String? get _remoteUserId => _session.remoteUserId;

  String? get _remoteDisplayName => _session.remoteDisplayName;
  set _remoteDisplayName(String? value) => _session.remoteDisplayName = value;

  bool get _isInitiator => _session.isInitiator;
  set _isInitiator(bool value) => _session.isInitiator = value;

  String? get _activeTransferSessionId => _session.activeTransferSessionId;
  set _activeTransferSessionId(String? value) {
    final session = _sessionStore.switchToSession(value);
    session.activeTransferSessionId = value;
    _syncConnectionObservablesFrom(session);
  }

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
  int get maxConcurrentTransferSessions => switch (_admissionPolicy) {
        final BoundedTransferAdmissionPolicy policy =>
          policy.maxActiveAdmissions,
        SingleTransferAdmissionPolicy() => 1,
        _ => 0,
      };

  void _syncConnectionObservablesFrom(WebRTCTransferSession session) {
    connectionState.value = session.connectionState;
    iceConnectionState.value = session.iceConnectionState;
    iceGatheringState.value = session.iceGatheringState;
    dataChannelState.value = session.dataChannelState;
    turnDiagnostics.value = session.turnDiagnostics;
    activeConnectionRoute.value = session.activeConnectionRoute;
  }

  void _updateSessionConnectionSnapshot(
    String transferSessionId, {
    String? connectionStateValue,
    String? iceConnectionStateValue,
    String? iceGatheringStateValue,
    String? dataChannelStateValue,
    String? turnDiagnosticsValue,
    WebRTCConnectionRoute? connectionRoute,
  }) {
    final session = _sessionStore.ensureSession(transferSessionId);
    if (connectionStateValue != null) {
      session.connectionState = connectionStateValue;
    }
    if (iceConnectionStateValue != null) {
      session.iceConnectionState = iceConnectionStateValue;
    }
    if (iceGatheringStateValue != null) {
      session.iceGatheringState = iceGatheringStateValue;
    }
    if (dataChannelStateValue != null) {
      session.dataChannelState = dataChannelStateValue;
    }
    if (turnDiagnosticsValue != null) {
      session.turnDiagnostics = turnDiagnosticsValue;
    }
    if (connectionRoute != null) {
      session.activeConnectionRoute = connectionRoute;
    }
    if (_activeTransferSessionId == transferSessionId ||
        _sessionStore.currentSessionKey == transferSessionId) {
      _syncConnectionObservablesFrom(session);
    }
  }

  void _clearSessionConnectionSnapshot(WebRTCTransferSession session) {
    session.connectionState = '';
    session.iceConnectionState = '';
    session.iceGatheringState = '';
    session.dataChannelState = '';
    session.turnDiagnostics = '';
    session.activeConnectionRoute = WebRTCConnectionRoute.unknown;
    if (identical(_session, session) ||
        _sessionStore.currentSessionKey == session.activeTransferSessionId) {
      _syncConnectionObservablesFrom(session);
    }
  }
}
