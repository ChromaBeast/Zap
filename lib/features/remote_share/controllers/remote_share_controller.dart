import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'dart:io' show File, Platform;
import 'package:unishare_app/core/models/active_transfer.dart';
import 'package:unishare_app/core/models/shareable_file.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/webrtc/webrtc_manager.dart';
import 'package:unishare_app/core/services/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/services/qr/qr_module_manager.dart';
import 'package:unishare_app/core/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/core/services/friends/friends_service.dart';
import 'package:unishare_app/core/services/transfer/direct/direct_transfer_service.dart';
import 'package:unishare_app/core/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/core/services/storage/storage_health_service.dart';
import 'package:unishare_app/core/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:unishare_app/core/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/core/services/notification/notification_service.dart';
import 'package:unishare_app/core/utils/transfer_checksum.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/core/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/core/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:unishare_app/core/utils/transfer_string_utils.dart';

part 'core/remote_share_transfer_mixin.dart';
part 'core/remote_share_direct_transfer_mixin.dart';
part 'core/remote_share_nudge_mixin.dart';
part 'core/remote_share_webrtc_mixin.dart';
part 'core/remote_share_webrtc_accept.dart';
part 'core/remote_share_request_mixin.dart';
part 'core/remote_share_preflight_mixin.dart';
part 'send/remote_share_friend_send_mixin.dart';
part 'send/remote_share_friend_send_transfer_mixin.dart';
part 'send/remote_share_device_send_mixin.dart';
part 'ui/remote_share_picker_mixin.dart';
part 'ui/remote_share_dialogs_mixin.dart';
part 'ui/remote_share_dialog_helpers.dart';
part 'ui/remote_share_friend_dialog_helper.dart';
part 'ui/remote_share_external_share_mixin.dart';

// Top-level library constants — accessible in all part files.
const _maxTransfers = 10;
const _completedTransferCleanupSeconds = 30;
const _nudgeDebounceSeconds = 30;
const _maxFileSizeBytes = 2 * 1024 * 1024 * 1024;

/// Shared state + abstract cross-mixin method stubs.
/// All functional mixins use `on _RemoteShareStateMixin` to avoid a
/// circular superinterface dependency with `RemoteShareController` itself.
mixin _RemoteShareStateMixin on GetxController {
  // ── Abstract service accessors (implemented by RemoteShareController) ──────
  AuthService get _authService;
  DeviceService get _deviceService;
  TransferRequestService get _requestService;
  WebRTCManager get _webRTCManager;
  FriendsService get _friendsService;
  TransferTelemetryService get _telemetry;
  DirectTransferService get _directTransferService;

  // ── Observable state ──────────────────────────────────────────────────────
  final _activeRemoteTransfers = <ActiveTransfer>[].obs;
  List<ActiveTransfer> get activeRemoteTransfers => _activeRemoteTransfers;
  final selectedFiles = <ShareableFile>[].obs;

  // ── Runtime state ─────────────────────────────────────────────────────────
  final Map<String, Timer> _transferCleanupTimers = {};
  String? _currentTransferId;
  final Set<String> _requestActionsInFlight = {};
  final Map<String, DateTime> _lastNudgeTimes = {};
  Worker? _incomingRequestsWorker;

  // ── WebRTC listener handles ───────────────────────────────────────────────
  void Function(String, double)? _progressListener;
  void Function(String, int, int)? _resumeListener;
  void Function(String, int, int)? _senderResumeListener;
  void Function(String, String)? _fileReceivedListener;
  bool Function(IncomingTransferRequest request)? _incomingRequestHandler;

  // ── Cross-mixin abstract stubs (each implemented by the matching mixin) ───
  void _addTransfer(ActiveTransfer t);
  void _updateTransfer(String id,
      {String? status, double? progress, String? detail});
  void _setTransferActions(String transferId,
      {String? primaryLabel,
      VoidCallback? primaryAction,
      String? secondaryLabel,
      VoidCallback? secondaryAction});
  void _scheduleTransferCleanup(String id);
  String? _firstActiveDownloadId();
  String _formatRateLimitWait(Duration wait);
  void _applyRateLimitToTransfer(String id, String uid,
      {Duration? retryAfter, required bool serverTriggered});
  Future<void> _sendSocialNudge(
      String recipientUid, String recipientDeviceId, String filename);
  Future<void> _sendFriendNudge(String uid, String filename);
  Future<void> _initiateTransfer(ShareableFile file, DeviceModel device);
  Future<void> _startTransferToUserDevice(
      ShareableFile file, String targetUid, String targetDeviceId,
      {String? transferId});
  Future<void> _sendDirectFileToTarget({
    required ShareableFile file,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    String? transferId,
  });
  Future<void> sendSelectedFilesToDevice(DeviceModel device);
  Future<void> sendSelectedFilesToFriend(String uid, String name);
}

class RemoteShareController extends GetxController
    with
        _RemoteShareStateMixin,
        _RemoteShareTransferMixin,
        _RemoteShareNudgeMixin,
        _RemoteShareDirectTransferMixin,
        _RemoteShareWebRTCMixin,
        _RemoteShareRequestMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareFriendSendTransferMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerMixin,
        _RemoteShareDialogsMixin,
        _RemoteShareExternalShareMixin {
  // ── Stored service instances (constructor-injected) ───────────────────────
  final AuthService _authServiceImpl;
  final DeviceService _deviceServiceImpl;
  final TransferRequestService _requestServiceImpl;
  final WebRTCManager _webRTCManagerImpl;
  final FriendsService _friendsServiceImpl;
  final TransferTelemetryService _telemetryImpl;
  final DirectTransferService _directTransferServiceImpl;

  RemoteShareController({
    AuthService? authService,
    DeviceService? deviceService,
    TransferRequestService? requestService,
    WebRTCManager? webRTCManager,
    FriendsService? friendsService,
    TransferTelemetryService? telemetry,
    DirectTransferService? directTransferService,
  })  : _authServiceImpl = authService ?? Get.find<AuthService>(),
        _deviceServiceImpl = deviceService ?? Get.find<DeviceService>(),
        _requestServiceImpl =
            requestService ?? Get.find<TransferRequestService>(),
        _webRTCManagerImpl = webRTCManager ?? WebRTCManager.to,
        _friendsServiceImpl = friendsService ?? Get.find<FriendsService>(),
        _telemetryImpl = telemetry ?? Get.find<TransferTelemetryService>(),
        _directTransferServiceImpl =
            directTransferService ?? Get.find<DirectTransferService>();

  // ── Satisfy abstract service getters ─────────────────────────────────────
  @override
  AuthService get _authService => _authServiceImpl;
  @override
  DeviceService get _deviceService => _deviceServiceImpl;
  @override
  TransferRequestService get _requestService => _requestServiceImpl;
  @override
  WebRTCManager get _webRTCManager => _webRTCManagerImpl;
  @override
  FriendsService get _friendsService => _friendsServiceImpl;
  @override
  TransferTelemetryService get _telemetry => _telemetryImpl;
  @override
  DirectTransferService get _directTransferService => _directTransferServiceImpl;

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();
    _initIncomingRequestListener();
  }

  @override
  void onClose() {
    _incomingRequestsWorker?.dispose();
    for (final t in _transferCleanupTimers.values) {
      t.cancel();
    }
    _transferCleanupTimers.clear();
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
    if (_incomingRequestHandler != null) {
      _webRTCManager.removeIncomingFileRequestHandler(_incomingRequestHandler!);
    }
    super.onClose();
  }
}
