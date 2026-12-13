part of '../remote_share_workflow.dart';

// The nudge methods are implemented by a later mixin in the composed
// workflow; analyzer cannot see those cross-mixin references here.
// ignore_for_file: unused_element, unused_element_parameter

mixin _RemoteShareStateMixin on AppFeatureState {
  AuthService get _authService;
  DeviceService get _deviceService;
  TransferRequestService get _requestService;
  TransferProgressService get _progressService;
  WebRTCManager get _webRTCManager;
  FriendsService get _friendsService;
  TransferTelemetryService get _telemetry;
  DirectTransferService get _directTransferService;
  TransferOrchestrationService get _orchestration;

  final _activeRemoteTransfers = <ActiveTransfer>[].signal;
  List<ActiveTransfer> get activeRemoteTransfers => _activeRemoteTransfers;

  /// Notifies whenever [activeRemoteTransfers] changes.
  Listenable get activeRemoteTransfersListenable => _activeRemoteTransfers;

  /// The Auto / Nearby / Internet choice. It is remembered across sends and
  /// restarts; see [ConnectionPreferences].
  final sendMode = TransferSendMode.auto.signal;

  /// Loads the remembered choice and saves every later change. Runs once,
  /// from `onInit`.
  @visibleForTesting
  void restoreSendMode() {
    final preferences = ConnectionPreferences();
    sendMode.value = preferences.sendMode;
    sendMode.addListener(() => preferences.sendMode = sendMode.value);
  }

  final selectedFiles = <ShareableFile>[].signal;
  final selectionSortMode = SelectionSortMode.name.signal;
  final selectionGroupMode = SelectionGroupMode.none.signal;
  final selectionDedupeSummary = const SelectionDedupeSummary().signal;
  final selectionPreviewState = const SelectionPreviewState().signal;
  final Map<String, Timer> _transferCleanupTimers = {};
  final Map<String, String> _transferSessionIds = {};
  String? _currentTransferId;
  final Set<String> _requestActionsInFlight = {};

  /// Target + selection keys of sends still running; see `_guardSend`.
  final Set<String> _selectionSendsInFlight = {};
  final Map<String, DateTime> _lastNudgeTimes = {};
  final Map<String, String> _transferRuntimeOwners = {};
  String? runtimeOwnerForTransfer(String transferId) =>
      _transferRuntimeOwners[transferId];
  final Map<String, TransferProgressWatchHandle> _runtimeWatchHandles = {};
  AppSubscription? _incomingRequestsAppSubscription;
  void Function(String, double)? _progressListener;
  void Function(String, int, int)? _resumeListener;
  void Function(String, int, int)? _senderResumeListener;
  void Function(String, String)? _fileReceivedListener;
  void Function(WebRTCTransferFinalization)? _transferFinalizedListener;
  bool Function(IncomingTransferRequest request)? _incomingRequestHandler;
  String _requestTransferId(String requestId) => 'remote_request:$requestId';

  void _addTransfer(ActiveTransfer t);
  void _updateTransfer(String id,
      {String? status,
      double? progress,
      String? detail,
      String? targetLabel,
      int? batchIndex,
      int? batchCount,
      int? transferredBytes,
      int? totalBytes,
      TransferUiPhase? phase,
      TransferFailureReason? failureReason});
  void _setTransferActions(
    String transferId, {
    String? primaryLabel,
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
    TransferActionKind? primaryKind,
    TransferActionKind? secondaryKind,
  });
  void _setLiveCancelAction(String transferId);
  void _handleTransferFinalized(WebRTCTransferFinalization finalization);
  void _scheduleTransferCleanup(String id);
  String? _firstActiveDownloadId();
  String _formatRateLimitWait(Duration wait);
  void _applyRateLimitToTransfer(
    String id,
    String uid, {
    Duration? retryAfter,
    required bool serverTriggered,
  });
  Future<void> _sendSocialNudge(
      String recipientUid, String recipientDeviceId, String filename,
      {int? fileCount, int? totalSize});
  Future<void> _sendFriendNudge(
    String uid,
    String filename, {
    String? requestId,
    int? fileCount,
    int? totalSize,
  });
  void _rememberRemoteFriendRecovery(
    ShareableFile file,
    String targetUid, {
    String? transferId,
    String? displayName,
  });
  void _rememberRemoteDirectRecovery({
    required List<ShareableFile> files,
    required List<String> transferIds,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
  });
  void _updateRemoteRecovery(Iterable<String> transferIds,
      {required String status, String? detail});
  void _clearRemoteRecovery(Iterable<String> transferIds);
  Future<void> initiateUserTransfer(ShareableFile file, String targetUid,
      {String? transferId});
  Future<void> _startTransferToUserDevice(
    ShareableFile file,
    String targetUid,
    String targetDeviceId, {
    String? transferId,
    String? friendRequestId,
  });
  Future<void> _sendDirectFileToTarget({
    required ShareableFile file,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    String? transferId,
    String? friendRequestId,
  });
  Future<void> sendSelectedFilesToDevice(DeviceModel device);
  Future<void> sendSelectedFilesToFriend(String uid, String name);
  void _watchTransferRuntime({
    required String transferId,
    required String senderUid,
  });

  bool _ensureAuthenticatedForSend() {
    final user = _authService.currentUser;
    if (user == null || user.isAnonymous) {
      AppToast.error(
        AppCopy.text('uia83cf3e4'),
        detail: AppCopy.text('uifc27d663'),
      );
      return false;
    }
    if (!_authService.hasVerifiedSession) {
      AppToast.error(
        AppCopy.text('ui141b4d41'),
        detail: AppCopy.text('ui82ed0536'),
      );
      return false;
    }
    return true;
  }
}
