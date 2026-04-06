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
  Future<void>? _preparedArtifactsWarmup;
  DateTime? _lastPreparedArtifactsWarmAt;
  bool _iceRestartInProgress = false;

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

  bool get _remoteSupportsCandidateBatching =>
      _session.remoteSupportsCandidateBatching;
  set _remoteSupportsCandidateBatching(bool value) =>
      _session.remoteSupportsCandidateBatching = value;

  String? get _activeTransferSessionId => _session.activeTransferSessionId;
  set _activeTransferSessionId(String? value) {
    final session = _sessionStore.switchToSession(value);
    session.activeTransferSessionId = value;
    _syncConnectionObservablesFrom(session);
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

  void _syncConnectionObservablesForSession(String? transferSessionId) {
    if (transferSessionId != null &&
        transferSessionId != _sessionStore.currentSessionKey) {
      return;
    }
    _syncConnectionObservablesFrom(_session);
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
