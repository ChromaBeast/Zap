import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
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
import 'package:unishare_app/shared/services/system/storage/storage_health_service.dart';

class AuthenticatedSessionBinding extends Bindings {
  static bool _deferredTasksScheduled = false;

  @override
  void dependencies() {
    _putIfMissing(WebRTCManager(), permanent: true);
    _putIfMissing(DeviceService(), permanent: true);

    _putIfMissing(TransferSessionService(), permanent: true);
    _putIfMissing(TransferTransportOverrideService(), permanent: true);
    _putIfMissing(ReceivePreferencesService(), permanent: true);
    _putIfMissing(SendTargetPreferencesService(), permanent: true);
    _putIfMissing(TransferAutomationService(), permanent: true);
    _putIfMissing(TransferHistoryMetadataService(), permanent: true);
    _putIfMissing(TransferRecoveryService(), permanent: true);
    _putIfMissing(StorageHealthService(), permanent: true);
    _putIfMissing(TransferLogFileService(), permanent: true);
    _putIfMissing(TransferTelemetryService(), permanent: true);

    if (!Get.isRegistered<DirectTransferService>()) {
      Get.lazyPut<DirectTransferService>(
        () => DirectTransferService(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TransferRequestService>()) {
      Get.lazyPut<TransferRequestService>(
        () => TransferRequestService(),
        fenix: true,
      );
    }
    if (!Get.isRegistered<TransferProgressService>()) {
      Get.lazyPut<TransferProgressService>(
        () => TransferProgressService(),
        fenix: true,
      );
    }

    _putIfMissing(QRModuleManager(), permanent: true);
    if (!Get.isRegistered<NotificationService>()) {
      Get.lazyPut<NotificationService>(() => NotificationService(),
          fenix: true);
    }
    if (!Get.isRegistered<ShareService>()) {
      Get.lazyPut<ShareService>(() => ShareService(), fenix: true);
    }

    _putIfMissing(DiscoveryService(), permanent: true);
    _putIfMissing(OfflineNearbyService(), permanent: true);

    _scheduleDeferredTasks();
  }

  static Future<void> disposeDependencies() async {
    _deferredTasksScheduled = false;

    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>().cleanup();
    }

    await _deleteIfRegistered<OfflineNearbyService>();
    await _deleteIfRegistered<DiscoveryService>();
    await _deleteIfRegistered<ShareService>();
    await _deleteIfRegistered<NotificationService>();
    await _deleteIfRegistered<QRModuleManager>();
    await _deleteIfRegistered<TransferProgressService>();
    await _deleteIfRegistered<TransferRequestService>();
    await _deleteIfRegistered<DirectTransferService>();
    await _deleteIfRegistered<TransferTelemetryService>();
    await _deleteIfRegistered<TransferLogFileService>();
    await _deleteIfRegistered<StorageHealthService>();
    await _deleteIfRegistered<TransferRecoveryService>();
    await _deleteIfRegistered<TransferHistoryMetadataService>();
    await _deleteIfRegistered<TransferAutomationService>();
    await _deleteIfRegistered<SendTargetPreferencesService>();
    await _deleteIfRegistered<ReceivePreferencesService>();
    await _deleteIfRegistered<TransferTransportOverrideService>();
    await _deleteIfRegistered<TransferSessionService>();
    await _deleteIfRegistered<DeviceService>();
    await _deleteIfRegistered<WebRTCManager>();
  }

  void _scheduleDeferredTasks() {
    if (_deferredTasksScheduled) return;
    _deferredTasksScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<TransferLogFileService>()) {
        unawaited(Get.find<TransferLogFileService>().init().catchError((e) {
          Get.log('TransferLogFileService init error: $e');
          return Get.find<TransferLogFileService>();
        }));
      }

      if (Get.isRegistered<NotificationService>()) {
        final notificationService = Get.find<NotificationService>();
        unawaited(notificationService.init().catchError((e) {
          Get.log('NotificationService init error: $e');
          return notificationService;
        }));
      }

      if (Get.isRegistered<ShareService>()) {
        Get.find<ShareService>();
      }
    });
  }

  void _putIfMissing<T>(T dependency, {bool permanent = false}) {
    if (!Get.isRegistered<T>()) {
      Get.put<T>(dependency, permanent: permanent);
    }
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (Get.isRegistered<T>()) {
      await Get.delete<T>(force: true);
    }
  }
}
