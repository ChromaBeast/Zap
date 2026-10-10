import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show VoidCallback, kIsWeb;
import 'package:zap/shared/state/zap.dart';
import 'package:file_picker/file_picker.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

part 'mixins/local_share_state_mixin.dart';
part 'mixins/local_share_webrtc_mixin.dart';
part 'mixins/local_share_sender_mixin.dart';
part 'mixins/local_share_receiver_mixin.dart';

/// Handles file transfers between devices on the SAME account (local / LAN).
class LocalShareWorkflow extends AppFeatureState
    with
        _LocalShareStateMixin,
        _LocalShareReceiverMixin,
        _LocalShareSenderMixin,
        _LocalShareWebRTCMixin {
  @override
  final WebRTCManager _webRTCManager;
  @override
  final AuthService _authService;
  @override
  final DeviceService _deviceService;
  @override
  final TransferSessionService _sessionService;

  LocalShareWorkflow({
    WebRTCManager? webRTCManager,
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _sessionService = sessionService ?? Zap.find<TransferSessionService>();

  @override
  void onInit() {
    super.onInit();
    _bindWebRTCCallbacks();
  }

  @override
  void onClose() {
    _unbindWebRTCCallbacks();
    super.onClose();
  }
}

// Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬ Reusable accept dialog Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬Ã¢ââ¬
