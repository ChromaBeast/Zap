import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'dart:async';
import 'dart:io' show File, Platform, FileSystemException;

import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get_storage/get_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_approvals.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/terminal/web_rtc_terminal_effects.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/remote_share/widgets/send_target_picker_sheet.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

part 'mixins/remote_share_transfer_mixin.dart';
part 'mixins/remote_share_runtime_mixin.dart';
part 'mixins/remote_share_state_mixin.dart';
part 'mixins/remote_share_recovery_mixin.dart';
part 'mixins/remote_share_recovery_retry.dart';
part 'mixins/remote_share_direct_transfer_helpers.dart';
part 'mixins/remote_share_direct_transfer_retry.dart';
part 'mixins/remote_share_direct_transfer_setup.dart';
part 'mixins/remote_share_direct_transfer_batch.dart';
part 'mixins/remote_share_direct_transfer_batch_steps.dart';
part 'mixins/remote_share_direct_transfer_prepared.dart';
part 'mixins/remote_share_direct_transfer_batch_runtime.dart';
part 'mixins/remote_share_direct_transfer_batch_entries.dart';
part 'mixins/remote_share_nudge_mixin.dart';
part 'mixins/remote_share_webrtc_mixin.dart';
part 'mixins/remote_share_webrtc_cancel.dart';
part 'mixins/remote_share_webrtc_terminal.dart';
part 'mixins/remote_share_webrtc_accept.dart';
part 'mixins/remote_share_request_mixin.dart';
part 'mixins/remote_share_request_accept.dart';
part 'mixins/remote_share_preflight_mixin.dart';
part 'mixins/remote_share_friend_send_mixin.dart';
part 'mixins/remote_share_friend_request_wait.dart';
part 'mixins/remote_share_picker_target_flow.dart';
part 'mixins/remote_share_picker_file_selection.dart';
part 'mixins/remote_share_picker_folder_scan.dart';
part 'mixins/remote_share_picker_mixin.dart';
part 'mixins/remote_share_dialog_helpers.dart';
part 'mixins/remote_share_friend_dialog_helper.dart';

const _maxTransfers = 10;
const _nudgeDebounceSeconds = 30;
const _maxFileSizeBytes = friendInternetSendLimitBytes;

class RemoteShareWorkflow extends AppFeatureState
    with
        _RemoteShareStateMixin,
        _RemoteShareTransferMixin,
        _RemoteShareRuntimeMixin,
        _RemoteShareRecoveryMixin,
        _RemoteShareNudgeMixin,
        _RemoteShareDirectTransferMixin,
        _RemoteShareWebRTCMixin,
        _RemoteShareWebRTCCancel,
        _RemoteShareRequestMixin,
        _RemoteSharePreflightMixin,
        _RemoteShareFriendSendLookupMixin,
        _RemoteShareFriendSendActionsMixin,
        _RemoteShareFriendSendFailureMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareFriendSendTransferMixin,
        _RemoteShareDeviceSendMixin,
        _RemoteSharePickerTargetFlowMixin,
        _RemoteSharePickerFileSelectionMixin,
        _RemoteSharePickerFolderScanMixin,
        _RemoteSharePickerMixin,
        _RemoteShareDialogsMixin,
        _RemoteShareExternalShareMixin
    implements
        SmartTransferRemoteGateway,
        SmartTransferPreparedRemoteGateway,
        SmartTransferTargetedRemoteGateway {
  @override
  bool get supportsPreparedDeviceConnection => true;

  @override
  bool get supportsTargetedFriendSend => true;

  final AuthService _authServiceImpl;
  final DeviceService _deviceServiceImpl;
  final TransferRequestService _requestServiceImpl;
  final TransferProgressService _progressServiceImpl;
  final WebRTCManager _webRTCManagerImpl;
  final FriendsService _friendsServiceImpl;
  final TransferTelemetryService _telemetryImpl;
  final DirectTransferService _directTransferServiceImpl;
  final TransferOrchestrationService _orchestrationImpl;

  RemoteShareWorkflow({
    AuthService? authService,
    DeviceService? deviceService,
    TransferRequestService? requestService,
    TransferProgressService? progressService,
    WebRTCManager? webRTCManager,
    FriendsService? friendsService,
    TransferTelemetryService? telemetry,
    DirectTransferService? directTransferService,
    TransferOrchestrationService? orchestration,
  })  : _authServiceImpl = authService ?? Zap.find<AuthService>(),
        _deviceServiceImpl = deviceService ?? Zap.find<DeviceService>(),
        _requestServiceImpl =
            requestService ?? Zap.find<TransferRequestService>(),
        _progressServiceImpl =
            progressService ?? Zap.find<TransferProgressService>(),
        _webRTCManagerImpl = webRTCManager ?? WebRTCManager.to,
        _friendsServiceImpl = friendsService ?? Zap.find<FriendsService>(),
        _telemetryImpl = telemetry ?? Zap.find<TransferTelemetryService>(),
        _directTransferServiceImpl =
            directTransferService ?? Zap.find<DirectTransferService>(),
        _orchestrationImpl = TransferOrchestrationService.resolve(
          orchestration: orchestration,
          authService: authService,
          requestService: requestService,
          directTransferService: directTransferService,
          deviceService: deviceService,
        );

  @override
  AuthService get _authService => _authServiceImpl;
  @override
  DeviceService get _deviceService => _deviceServiceImpl;
  @override
  TransferRequestService get _requestService => _requestServiceImpl;
  @override
  TransferProgressService get _progressService => _progressServiceImpl;
  @override
  WebRTCManager get _webRTCManager => _webRTCManagerImpl;
  @override
  FriendsService get _friendsService => _friendsServiceImpl;
  @override
  TransferTelemetryService get _telemetry => _telemetryImpl;
  @override
  DirectTransferService get _directTransferService =>
      _directTransferServiceImpl;
  @override
  TransferOrchestrationService get _orchestration => _orchestrationImpl;

  DeviceService get deviceService => _deviceService;

  @override
  void onInit() {
    super.onInit();
    _initWebRTC();
    _initIncomingRequestListener();
    _restoreRemoteRecoveryTransfers();
    restoreSendMode();
  }

  @override
  void onClose() {
    _incomingRequestsAppSubscription?.dispose();
    for (final t in _transferCleanupTimers.values) {
      t.cancel();
    }
    _transferCleanupTimers.clear();
    _disposeWebRTC();
    for (final handle in _runtimeWatchHandles.values) {
      unawaited(handle.cancel());
    }
    _runtimeWatchHandles.clear();
    super.onClose();
  }

  @override
  Future<void> cancelTransfer(String transferId) async {
    await _cancelTransferFromUi(transferId);
  }
}
