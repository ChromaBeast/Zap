import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/bindings/authenticated_transfer_workflow_adapters.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/shared/services/share/share_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_planner.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/orchestration/transfer_orchestration_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/progress/transfer_progress_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';

class AuthenticatedSessionBinding extends AppModule {
  static bool _deferredTasksScheduled = false;

  @override
  void dependencies() {
    _lazyPutIfMissing(() => WebRTCManager());
    _putIfMissing(DeviceService(), permanent: true);

    _lazyPutIfMissing(() => TransferSessionService());
    _lazyPutIfMissing(() => TransferSessionReservationService());
    _lazyPutIfMissing(() => TransferTransportOverrideService());
    _lazyPutIfMissing(() => TransferFeatureFlagsService());
    _lazyPutIfMissing(() => ReceivePreferencesService());
    _lazyPutIfMissing(() => SendTargetPreferencesService());
    _lazyPutIfMissing(() => SendSchedulePresetService());
    _lazyPutIfMissing(() => TransferAutomationService());
    _lazyPutIfMissing(() => TransferHistoryMetadataService());
    _lazyPutIfMissing(() => TransferRecoveryService());
    _lazyPutIfMissing(() => StorageHealthService());
    _lazyPutIfMissing(() => TransferLogFileService());
    _lazyPutIfMissing(() => TransferTelemetryService());
    _lazyPutIfMissing(() => TransferOrchestrationService());

    if (!AppResources.isRegistered<DirectTransferService>()) {
      AppResources.lazyPut<DirectTransferService>(
        () => DirectTransferService(),
        fenix: true,
      );
    }
    if (!AppResources.isRegistered<LanDirectTransportService>()) {
      AppResources.lazyPut<LanDirectTransportService>(
        () => LanDirectTransportService(),
        fenix: true,
      );
    }
    _putIfMissing(LanDiscoveryService(), permanent: true);
    _putIfMissing(NearbyNativeTransportService(), permanent: true);
    if (!AppResources.isRegistered<SmartTransferRoutePlanner>()) {
      AppResources.lazyPut<SmartTransferRoutePlanner>(
        () => SmartTransferRoutePlanner(),
        fenix: true,
      );
    }
    if (!AppResources.isRegistered<TransferRequestService>()) {
      AppResources.lazyPut<TransferRequestService>(
        () => TransferRequestService(),
        fenix: true,
      );
    }
    if (!AppResources.isRegistered<TransferProgressService>()) {
      AppResources.lazyPut<TransferProgressService>(
        () => TransferProgressService(),
        fenix: true,
      );
    }
    if (!AppResources.isRegistered<IncomingTransferWorkflowService>()) {
      AppResources.lazyPut<IncomingTransferWorkflowService>(
        () => buildAuthenticatedIncomingTransferWorkflowService(
          requestService: AppResources.find<TransferRequestService>(),
        ),
        fenix: true,
      );
    }
    if (!AppResources.isRegistered<RemoteSendWorkflowService>()) {
      AppResources.lazyPut<RemoteSendWorkflowService>(
        buildAuthenticatedRemoteSendWorkflowService,
        fenix: true,
      );
    }

    _lazyPutIfMissing(() => QRModuleManager());
    if (!AppResources.isRegistered<NotificationService>()) {
      AppResources.lazyPut<NotificationService>(() => NotificationService(),
          fenix: true);
    }
    if (!AppResources.isRegistered<ShareService>()) {
      AppResources.lazyPut<ShareService>(() => ShareService(), fenix: true);
    }

    _putIfMissing(LocalNearbyService(), permanent: true);

    _scheduleDeferredTasks();
  }

  static Future<void> disposeDependencies() async {
    _deferredTasksScheduled = false;

    if (AppResources.isRegistered<NotificationService>()) {
      AppResources.find<NotificationService>().cleanup();
    }

    await _deleteIfRegistered<LocalNearbyService>();
    await _deleteIfRegistered<ShareService>();
    await _deleteIfRegistered<NotificationService>();
    await _deleteIfRegistered<QRModuleManager>();
    await _deleteIfRegistered<TransferProgressService>();
    await _deleteIfRegistered<TransferRequestService>();
    await _deleteIfRegistered<SmartTransferRoutePlanner>();
    await _deleteIfRegistered<NearbyNativeTransportService>();
    await _deleteIfRegistered<LanDiscoveryService>();
    await _deleteIfRegistered<LanDirectTransportService>();
    await _deleteIfRegistered<DirectTransferService>();
    await _deleteIfRegistered<TransferTelemetryService>();
    await _deleteIfRegistered<TransferOrchestrationService>();
    await _deleteIfRegistered<TransferLogFileService>();
    await _deleteIfRegistered<RemoteSendWorkflowService>();
    await _deleteIfRegistered<IncomingTransferWorkflowService>();
    await _deleteIfRegistered<StorageHealthService>();
    await _deleteIfRegistered<TransferRecoveryService>();
    await _deleteIfRegistered<TransferHistoryMetadataService>();
    await _deleteIfRegistered<TransferAutomationService>();
    await _deleteIfRegistered<SendTargetPreferencesService>();
    await _deleteIfRegistered<SendSchedulePresetService>();
    await _deleteIfRegistered<ReceivePreferencesService>();
    await _deleteIfRegistered<TransferTransportOverrideService>();
    await _deleteIfRegistered<TransferFeatureFlagsService>();
    await _deleteIfRegistered<TransferSessionReservationService>();
    await _deleteIfRegistered<TransferSessionService>();
    await _deleteIfRegistered<DeviceService>();
    await _deleteIfRegistered<WebRTCManager>();
  }

  void _scheduleDeferredTasks() {
    if (_deferredTasksScheduled) return;
    _deferredTasksScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        if (AppResources.isRegistered<TransferLogFileService>()) {
          unawaited(AppResources.find<TransferLogFileService>().init().catchError((e) {
            AppResources.log('TransferLogFileService init error: $e');
            return AppResources.find<TransferLogFileService>();
          }));
        }

        if (AppResources.isRegistered<NotificationService>()) {
          final notificationService = AppResources.find<NotificationService>();
          unawaited(notificationService.init().catchError((e) {
            AppResources.log('NotificationService init error: $e');
            return notificationService;
          }));
        }

        if (AppResources.isRegistered<ShareService>()) {
          AppResources.find<ShareService>();
        }
      });
    });
  }

  void _putIfMissing<T>(T dependency, {bool permanent = false}) {
    if (!AppResources.isRegistered<T>()) {
      AppResources.put<T>(dependency, permanent: permanent);
    }
  }

  void _lazyPutIfMissing<T>(T Function() builder, {bool fenix = false}) {
    if (!AppResources.isRegistered<T>()) {
      AppResources.lazyPut<T>(builder, fenix: fenix);
    }
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (AppResources.isRegistered<T>()) {
      await AppResources.delete<T>(force: true);
    }
  }
}
