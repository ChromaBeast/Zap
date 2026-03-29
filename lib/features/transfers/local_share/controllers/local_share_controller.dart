import 'dart:async';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:unishare_app/shared/models/active_transfer.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/models/transfer_ui_phase.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/services/system/storage/storage_health_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/shared/widgets/dialogs/transfer_accept_dialog.dart';
import 'package:unishare_app/shared/utils/transfer_string_utils.dart';

part 'mixins/local_share_state_mixin.dart';
part 'mixins/local_share_webrtc_mixin.dart';
part 'mixins/local_share_sender_mixin.dart';
part 'mixins/local_share_receiver_mixin.dart';

/// Handles file transfers between devices on the SAME account (local / LAN).
class LocalShareController extends GetxController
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

  LocalShareController({
    WebRTCManager? webRTCManager,
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
  })  : _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>();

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

// â”€â”€â”€ Reusable accept dialog â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
