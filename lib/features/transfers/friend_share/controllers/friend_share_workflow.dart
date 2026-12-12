import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/features/transfers/shared/utils/storage_rejection_detail.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_admission.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_approvals.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/terminal/web_rtc_terminal_effects.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/dialogs/app_dialog.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';

part 'mixins/friend_share_workflow_impl.dart';
part 'mixins/friend_share_sender_single.dart';
part 'mixins/friend_share_sender_single_support.dart';
part 'mixins/friend_share_sender_batch.dart';
part 'mixins/friend_share_sender_batch_support.dart';
part 'mixins/friend_share_sender_logic.dart';
part 'mixins/friend_share_sender_connection.dart';
part 'mixins/friend_share_sender_connection_setup.dart';
part 'mixins/friend_share_queue.dart';
part 'mixins/friend_share_preflight.dart';
part 'mixins/friend_share_recovery.dart';
part 'mixins/friend_share_receiver_handler.dart';
part 'mixins/friend_share_receiver_prompt.dart';
part 'mixins/friend_share_receiver_progress.dart';
part 'mixins/friend_share_receiver_progress_terminal.dart';
part 'mixins/friend_share_receiver_logic.dart';
part 'mixins/friend_share_receiver_plan.dart';
part 'mixins/friend_share_webrtc.dart';
part 'mixins/friend_share_webrtc_terminal.dart';
part 'mixins/friend_share_sender_batch_setup.dart';
part 'mixins/friend_share_sender_single_failure_support.dart';
part '../utils/friend_share_helpers.dart';

class _BatchFileDescriptor {
  final ShareableFile file;
  final String transferId;
  final String? targetLabel;
  final int? batchIndex;
  final int? batchCount;
  final TransferUiPhase? phase;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _BatchFileDescriptor({
    required this.file,
    required this.transferId,
    this.targetLabel,
    this.batchIndex,
    this.batchCount,
    this.phase,
  });
}

class _QueuedFriendTransfer {
  final List<_BatchFileDescriptor> descriptors;
  final String friendUid;
  final String? friendName;
  final Completer<void> completer;

  /// True when the user already accepted the offline-recipient prompt before
  /// the job was queued, so preflight must not ask a second time.
  final bool offlineConfirmed;
  _QueuedFriendTransfer({
    required this.descriptors,
    required this.friendUid,
    this.friendName,
    required this.completer,
    this.offlineConfirmed = false,
  });
}
