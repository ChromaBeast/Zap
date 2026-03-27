import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/networking/discovery/discovery_service.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/services/sharing/notification/notification_service.dart';
import 'package:unishare_app/core/services/sharing/qr/qr_module_manager.dart';
import 'package:unishare_app/core/services/sharing/share/share_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/direct/direct_transfer_service.dart';
import 'package:unishare_app/core/services/sharing/targets/send_target_preferences_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/automation/transfer_automation_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/progress/transfer_progress_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/recovery/transfer_recovery_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/requests/transfer_request_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/telemetry/transfer_log_file_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:unishare_app/core/services/system/history/history_service.dart';
import 'package:unishare_app/core/services/system/onboarding/onboarding_service.dart';
import 'package:unishare_app/core/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/core/services/system/shorebird/shorebird_service.dart';
import 'package:unishare_app/core/services/system/storage/storage_health_service.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/friends/controllers/friends_controller.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/main/controllers/main_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

/// Central DI registration.
///
/// All services are registered here so [main.dart] stays lean.
/// Permanent services are registered with `Get.put(..., permanent: true)`.
/// Lazily-resolved services use `Get.lazyPut(..., fenix: true)`.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    // ── Firebase ─────────────────────────────────────────────────────────────
    Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);

    // ── Auth & Identity ───────────────────────────────────────────────────────
    Get.put(AuthService(), permanent: true);

    // ── Networking layer ──────────────────────────────────────────────────────
    Get.put(WebRTCManager(), permanent: true);
    Get.put(DeviceService(), permanent: true);
    Get.put(DiscoveryService(), permanent: true);
    Get.put(OfflineNearbyService(), permanent: true);

    // ── Transfer core ─────────────────────────────────────────────────────────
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

    // ── Sharing & communication ───────────────────────────────────────────────
    Get.put(QRModuleManager(), permanent: true);
    Get.lazyPut<NotificationService>(() => NotificationService(), fenix: true);
    Get.lazyPut<ShareService>(() => ShareService(), fenix: true);
    Get.lazyPut<FriendsService>(() => FriendsService(), fenix: true);

    // ── System services ───────────────────────────────────────────────────────
    Get.put(HistoryService(), permanent: true);
    Get.put(OnboardingService(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    Get.put(ShorebirdService(), permanent: true);

    // ── UI / Theme ────────────────────────────────────────────────────────────
    Get.put(ThemeController(), permanent: true);

    // ── Tab controllers ───────────────────────────────────────────────────────
    // Registered here because AuthWrapper renders MainScreen as a widget
    // (not via Get.toNamed), so HomeBinding never fires automatically.
    Get.lazyPut<MainController>(() => MainController(), fenix: true);
    Get.lazyPut<FriendsController>(() => FriendsController(), fenix: true);
    Get.lazyPut<HistoryController>(() => HistoryController(), fenix: true);

    // ── Share-mode controllers ────────────────────────────────────────────────
    Get.lazyPut<LocalShareController>(() => LocalShareController(),
        fenix: true);
    Get.lazyPut<FriendShareController>(() => FriendShareController(),
        fenix: true);
    Get.lazyPut<RemoteShareController>(() => RemoteShareController(),
        fenix: true);

    // ── Deferred startup tasks ────────────────────────────────────────────────
    _scheduleDeferredTasks();
  }

  void _scheduleDeferredTasks() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(Get.find<TransferLogFileService>().init().catchError((e) {
        Get.log('TransferLogFileService init error: $e');
        return Get.find<TransferLogFileService>();
      }));

      final ns = Get.find<NotificationService>();
      unawaited(ns.init().catchError((e) {
        Get.log('NotificationService init error: $e');
        return ns;
      }));

      // Warm ShareService so it subscribes to its stream immediately.
      Get.find<ShareService>();
    });
  }
}
