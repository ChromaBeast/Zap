part of 'friend_share_controller.dart';

/// Handles friend-to-friend WebRTC transfers.
class FriendShareController extends GetxController {
  final WebRTCManager _webRTCManager;
  final TransferRequestService _requestService;
  final TransferProgressService _progressService;
  final DeviceService _deviceService;
  final AuthService _authService;
  final TransferSessionService _sessionService;
  final FriendsService _friendsService;
  final TransferTelemetryService _telemetry;

  FriendShareController({
    WebRTCManager? webRTCManager,
    TransferRequestService? requestService,
    TransferProgressService? progressService,
    DeviceService? deviceService,
    AuthService? authService,
    TransferSessionService? sessionService,
    FriendsService? friendsService,
    TransferTelemetryService? telemetry,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _requestService = requestService ?? Get.find<TransferRequestService>(),
        _progressService =
            progressService ?? Get.find<TransferProgressService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _authService = authService ?? Get.find<AuthService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>(),
        _friendsService = friendsService ?? Get.find<FriendsService>(),
        _telemetry = telemetry ?? Get.find<TransferTelemetryService>();

  // transferId -> transfer map. Sender and receiver maintain their own rows.
  final _transfers = <String, Map<String, dynamic>>{}.obs;
  List<Map<String, dynamic>> get transfers => _transfers.values.toList();

  // Incoming request dialogs.
  final Set<String> _handledRequestIds = {};
  String? _activeDialogRequestId;
  final Map<String, DateTime> _autoAcceptSenders = {};
  static const int _autoAcceptWindowSeconds = 120;

  // Social nudge debounce
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};

  // Track the transferId active on sender side (for onProgress binding).
  String? _activeSenderTransferId;

  static const int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024;

  final List<_QueuedFriendTransfer> _sendQueue = [];
  bool _isProcessingQueue = false;

  @override
  void onInit() {
    super.onInit();
    _bindWebRTCCallbacks();
    _watchIncomingRequests();
    // Process requests that arrived before onInit was called.
    final existing = _requestService.incomingRequests;
    if (existing.isNotEmpty) {
      _handleRequests(existing);
    }
  }

  @override
  void onClose() {
    _progressService.onClose();
    super.onClose();
  }
}
