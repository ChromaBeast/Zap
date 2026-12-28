part of '../friend_share_workflow.dart';

/// Handles friend-to-friend WebRTC transfers.
class FriendShareWorkflow extends AppFeatureState {
  final WebRTCManager _webRTCManager;
  final TransferRequestService _requestService;
  final TransferProgressService _progressService;
  final DeviceService _deviceService;
  final AuthService _authService;
  final FriendsService _friendsService;
  final TransferTelemetryService _telemetry;
  final DirectTransferService _directTransferService;
  final TransferOrchestrationService _orchestration;

  FriendShareWorkflow({
    WebRTCManager? webRTCManager,
    TransferRequestService? requestService,
    TransferProgressService? progressService,
    DeviceService? deviceService,
    AuthService? authService,
    FriendsService? friendsService,
    TransferTelemetryService? telemetry,
    DirectTransferService? directTransferService,
    TransferOrchestrationService? orchestration,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _requestService = requestService ?? Zap.find<TransferRequestService>(),
        _progressService =
            progressService ?? Zap.find<TransferProgressService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _authService = authService ?? Zap.find<AuthService>(),
        _friendsService = friendsService ?? Zap.find<FriendsService>(),
        _telemetry = telemetry ?? Zap.find<TransferTelemetryService>(),
        _directTransferService =
            directTransferService ?? Zap.find<DirectTransferService>(),
        _orchestration = TransferOrchestrationService.resolve(
          orchestration: orchestration,
          authService: authService,
          requestService: requestService,
          directTransferService: directTransferService,
          deviceService: deviceService,
        );

  // transferId -> transfer row. Sender and receiver maintain their own rows.
  final _transfers = <String, ActiveTransfer>{}.signal;
  List<ActiveTransfer> get transfers => _transfers.values.toList();

  /// Notifies whenever [transfers] changes, for non-widget observers.
  Listenable get transfersListenable => _transfers;

  // Incoming request dialogs.
  final Set<String> _handledRequestIds = {};
  final Set<String> _requestActionsInFlight = {};
  final Set<String> _requestPromptsInFlight = {};
  StreamSubscription<List<TransferRequest>>? _incomingRequestsSub;

  // Social nudge debounce
  static const _nudgeDebounceSeconds = 30;
  final Map<String, DateTime> _lastNudgeTimes = {};
  final Map<String, Timer> _cleanupTimers = {};
  final Map<String, String> _transferSessionIds = {};
  final Set<String> _lanTransferIds = {};
  final Map<String, DateTime> _transferStartedAt = {};
  final Map<String, String> _transferRuntimeOwners = {};
  String? runtimeOwnerForTransfer(String transferId) =>
      _transferRuntimeOwners[transferId];
  final Map<String, TransferProgressWatchHandle> _runtimeWatchHandles = {};

  int _transferSequence = 0;
  void Function(String transferId, double progress)? _progressListener;
  void Function(String transferId, int receivedBytes, int totalBytes)?
      _resumeListener;
  void Function(String transferId, int offset, int totalBytes)?
      _senderResumeListener;
  void Function(String transferId, String path)? _fileReceivedListener;
  void Function(WebRTCTransferFinalization finalization)?
      _transferFinalizedListener;

  static const int _maxFileSizeBytes = friendInternetSendLimitBytes;

  final List<_QueuedFriendTransfer> _sendQueue = [];
  bool _isProcessingQueue = false;

  @override
  void onInit() {
    super.onInit();
    _bindWebRTCCallbacks();
    _watchIncomingRequests();
    _restoreFriendRecoveryTransfers();
    // Pre-verify WebRTC support on init so the result is cached by the time
    // the user taps Send, eliminating the cold-start RTCPeerConnection delay.
    unawaited(_webRTCManager.verifyPeerConnectionSupport());
    // Process requests that arrived before onInit was called.
    final existing = _requestService.incomingRequests;
    if (existing.isNotEmpty) {
      _handleRequests(existing);
    }
  }

  @override
  void onClose() {
    _incomingRequestsSub?.cancel();
    for (final timer in _cleanupTimers.values) {
      timer.cancel();
    }
    _cleanupTimers.clear();
    if (_progressListener != null) {
      _webRTCManager.removeProgressListener(_progressListener!);
    }
    if (_resumeListener != null) {
      _webRTCManager.removeResumeListener(_resumeListener!);
    }
    if (_senderResumeListener != null) {
      _webRTCManager.removeSenderResumeListener(_senderResumeListener!);
    }
    if (_fileReceivedListener != null) {
      _webRTCManager.removeFileReceivedListener(_fileReceivedListener!);
    }
    if (_transferFinalizedListener != null) {
      _webRTCManager
          .removeTransferFinalizedListener(_transferFinalizedListener!);
    }
    for (final handle in _runtimeWatchHandles.values) {
      unawaited(handle.cancel());
    }
    _runtimeWatchHandles.clear();
    super.onClose();
  }

  /// Attempts to open the incoming request dialog if any pending requests exist.
  /// Returns true if incoming requests were surfaced for the user.
  bool promptIncomingRequestDialog() {
    final requests = _requestService.incomingRequests;
    if (requests.isEmpty) return false;
    _handleRequests(requests);
    return requests.any((req) => req.isPending);
  }

  Future<bool> handleIncomingRequestAction(
    TransferRequest request, {
    required bool accept,
    bool allowUiFeedback = true,
  }) async {
    _handledRequestIds.add(request.id);

    // Notification actions can race with an already-visible incoming-request
    // modal. Close it first so follow-up toasts do not render behind the dialog.
    if (allowUiFeedback && (Zap.isDialogOpen ?? false)) {
      Zap.back();
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }

    if (accept && !_friendFilesSafeToAutoAccept(_filesOfRequest(request))) {
      // The notification shows one name chosen by the sender. Risky, large or
      // many files need the dialog that lists them all.
      _handledRequestIds.remove(request.id);
      if (!allowUiFeedback) return false;
      unawaited(_promptRequestAcceptance(request));
      return true;
    }
    if (accept) {
      return _acceptRequest(request, allowUiFeedback: allowUiFeedback);
    } else {
      await _requestService.rejectRequest(request.id);
    }

    return true;
  }

  bool _tryAcquireTransferAdmission({
    required String context,
    required WebRTCTransferAdmissionKind kind,
    String? transferId,
  }) {
    final admission = WebRTCTransferAdmission(
      context: context,
      kind: kind,
      transferId: transferId,
    );
    if (_webRTCManager.tryAcquireTransferAdmission(admission)) {
      return true;
    }
    final activeContext = _webRTCManager.activeTransferSlot;
    AppToast.info(
      AppCopy.text('uia130993f'),
      detail: activeContext == null
          ? AppCopy.text('ui17da6d71')
          : AppCopy.text('ui10380094', [(activeContext).toString()]),
    );
    return false;
  }

  void _releaseTransferSlotIfIdle({String? reason}) {
    final hasActiveTransfers = _transfers.values.any((transfer) {
      return !transfer.phase.isTerminal &&
          !TransferStringUtils.isTerminalStatus(transfer.status);
    });
    if (!hasActiveTransfers) {
      _webRTCManager.releaseTransferAdmission(reason: reason);
    }
  }

  void _releaseTransferAdmissionFor(String transferId, {String? reason}) {
    _webRTCManager.releaseTransferAdmission(
      transferId: transferId,
      reason: reason,
    );
    _releaseTransferSlotIfIdle(reason: reason);
  }

  void _releaseIncomingRequestAdmission(String requestId, {String? reason}) {
    _webRTCManager.releaseTransferAdmission(
      context: 'friend_receive:$requestId',
      reason: reason,
    );
    _releaseTransferSlotIfIdle(reason: reason);
  }
}
