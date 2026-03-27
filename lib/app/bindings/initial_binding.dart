import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/discovery/discovery_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_service.dart';
import 'package:unishare_app/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:unishare_app/features/transfers/shared/services/share/share_service.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/services/system/onboarding/onboarding_service.dart';
import 'package:unishare_app/shared/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_service.dart';
import 'package:unishare_app/shared/services/system/storage/storage_health_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);

    Get.put(AuthService(), permanent: true);
    Get.put(ThemeController(), permanent: true);

    Get.put(WebRTCManager(), permanent: true);
    Get.put(DeviceService(), permanent: true);
    Get.put(DiscoveryService(), permanent: true);
    Get.put(OfflineNearbyService(), permanent: true);

    Get.put(TransferSessionService(), permanent: true);
    Get.put(TransferTransportOverrideService(), permanent: true);
    Get.put(ReceivePreferencesService(), permanent: true);
    Get.put(SendTargetPreferencesService(), permanent: true);
    Get.put(TransferAutomationService(), permanent: true);
    Get.put(TransferHistoryMetadataService(), permanent: true);
    Get.put(TransferRecoveryService(), permanent: true);
    Get.put(StorageHealthService(), permanent: true);
    Get.put(TransferLogFileService(), permanent: true);
    Get.put(TransferTelemetryService(), permanent: true);
    Get.lazyPut<DirectTransferService>(() => DirectTransferService(),
        fenix: true);
    Get.lazyPut<TransferRequestService>(() => TransferRequestService(),
        fenix: true);
    Get.lazyPut<TransferProgressService>(() => TransferProgressService(),
        fenix: true);

    Get.put(QRModuleManager(), permanent: true);
    Get.lazyPut<NotificationService>(() => NotificationService(), fenix: true);
    Get.lazyPut<ShareService>(() => ShareService(), fenix: true);

    Get.put(OnboardingService(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    Get.put(ShorebirdService(), permanent: true);

    _scheduleDeferredTasks();
  }

  void _scheduleDeferredTasks() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(Get.find<TransferLogFileService>().init().catchError((e) {
        Get.log('TransferLogFileService init error: $e');
        return Get.find<TransferLogFileService>();
      }));

      final notificationService = Get.find<NotificationService>();
      unawaited(notificationService.init().catchError((e) {
        Get.log('NotificationService init error: $e');
        return notificationService;
      }));

      Get.find<ShareService>();
    });
  }
}
