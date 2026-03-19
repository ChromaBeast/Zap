part of '../webrtc_manager.dart';

mixin _WebRTCManagerConnectionState {
  WebRTCSignalingService? _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;

  StreamSubscription? _networkSubscription;
  StreamSubscription? _authSub;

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
      {
        'urls': [
          'turn:openrelay.metered.ca:80',
          'turn:openrelay.metered.ca:443',
          'turn:openrelay.metered.ca:443?transport=tcp',
        ],
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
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
  String? _remoteDeviceId;
  String? _remoteUserId;
  String? _remoteDisplayName;
  bool _isInitiator = false;
  bool _allowPrivateHostCandidates = true;
  int _autoAcceptRemaining = 0;
  String? _activeTransferSessionId;
  String? _activeTransferSlot;
  String? _lastSelectedIcePairLogKey;

  RTCDataChannelState? get currentDataChannelState => _dataChannel?.state;
  List<WebRTCDebugEvent> get debugEvents => List.unmodifiable(_debugEvents);
  String? get activeTransferSlot => _activeTransferSlot;
  WebRTCConnectionRoute get currentConnectionRoute =>
      activeConnectionRoute.value;
  String get currentTurnDiagnostics => turnDiagnostics.value;
}
