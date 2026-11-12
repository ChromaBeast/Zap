import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';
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
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/admission/transfer_admission_service.dart';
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
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';

class AuthenticatedSessionBinding extends AppModule {
  static bool _deferredTasksScheduled = false;

  /// Shared by every transport and [NotificationService] in this isolate so
  /// a notification Cancel reaches whichever transport owns the transfer.
  static final transferCancelRouter = TransferCancelRouter();

  @override
  void dependencies() {
    _putIfMissing(AppDatabase.new, permanent: true);
    _lazyPutIfMissing(() => WebRTCManager(cancelRouter: transferCancelRouter));
    _putIfMissing(DeviceService.new, permanent: true);

    _lazyPutIfMissing(() => TransferSessionService());
    _lazyPutIfMissing(() => TransferSessionReservationService());
    _lazyPutIfMissing(() => TransferTransportOverrideService());
    _lazyPutIfMissing(() => TransferFeatureFlagsService());
    _lazyPutIfMissing(() => ReceivePreferencesService());
    _lazyPutIfMissing(() => SendTargetPreferencesService());
    _lazyPutIfMissing(() => TransferAdmissionService());
    _lazyPutIfMissing(() => TransferAutomationService());
    _lazyPutIfMissing(() => TransferHistoryMetadataService());
    _lazyPutIfMissing(() => TransferRecoveryService());
    _lazyPutIfMissing(() => StorageHealthService());
    _lazyPutIfMissing(() => TransferLogFileService());
    _lazyPutIfMissing(() => TransferTelemetryService());
    _lazyPutIfMissing(() => TransferOrchestrationService());

    if (!Zap.isRegistered<DirectTransferService>()) {
      Zap.lazyPut<DirectTransferService>(
        () => DirectTransferService(),
        fenix: true,
      );
    }
    if (CapabilityDetector.hasLanTransportSupport()) {
      if (!Zap.isRegistered<LanDirectTransportService>()) {
        Zap.lazyPut<LanDirectTransportService>(
          () => LanDirectTransportService(cancelRouter: transferCancelRouter),
          fenix: true,
        );
      }
      _putIfMissing(LanDiscoveryService.new, permanent: true);
    }
    if (CapabilityDetector.hasNearbyDiscoverySupport()) {
      _putIfMissing(
          () =>
              NearbyNativeTransportService(cancelRouter: transferCancelRouter),
          permanent: true);
    }
    if (!Zap.isRegistered<SmartTransferRoutePlanner>()) {
      Zap.lazyPut<SmartTransferRoutePlanner>(
        () => SmartTransferRoutePlanner(),
        fenix: true,
      );
    }
    if (!Zap.isRegistered<TransferRequestService>()) {
      Zap.lazyPut<TransferRequestService>(
        () => TransferRequestService(),
        fenix: true,
      );
    }
    if (!Zap.isRegistered<TransferProgressService>()) {
      Zap.lazyPut<TransferProgressService>(
        () => TransferProgressService(),
        fenix: true,
      );
    }
    if (!Zap.isRegistered<IncomingTransferWorkflowService>()) {
      Zap.lazyPut<IncomingTransferWorkflowService>(
        () => buildAuthenticatedIncomingTransferWorkflowService(
          requestService: Zap.find<TransferRequestService>(),
        ),
        fenix: true,
      );
    }
    if (!Zap.isRegistered<RemoteSendWorkflowService>()) {
      Zap.lazyPut<RemoteSendWorkflowService>(
        buildAuthenticatedRemoteSendWorkflowService,
        fenix: true,
      );
    }

    _lazyPutIfMissing(() => QRModuleManager());
    if (!Zap.isRegistered<NotificationService>()) {
      Zap.lazyPut<NotificationService>(
          () => NotificationService(cancelRouter: transferCancelRouter),
          fenix: true);
    }
    if (!Zap.isRegistered<ShareService>()) {
      Zap.lazyPut<ShareService>(() => ShareService(), fenix: true);
    }

    if (CapabilityDetector.hasNearbyDiscoverySupport()) {
      _putIfMissing(
          () => LocalNearbyService(cancelRouter: transferCancelRouter),
          permanent: true);
    }

    _scheduleDeferredTasks();
  }

  static Future<void> disposeDependencies() async {
    _deferredTasksScheduled = false;

    if (Zap.isRegistered<NotificationService>()) {
      Zap.find<NotificationService>().cleanup();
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
    await _deleteIfRegistered<TransferAdmissionService>();
    await _deleteIfRegistered<SendTargetPreferencesService>();
    await _deleteIfRegistered<ReceivePreferencesService>();
    await _deleteIfRegistered<TransferTransportOverrideService>();
    await _deleteIfRegistered<TransferFeatureFlagsService>();
    await _deleteIfRegistered<TransferSessionReservationService>();
    await _deleteIfRegistered<TransferSessionService>();
    await _deleteIfRegistered<AppDatabase>();
    await _deleteIfRegistered<DeviceService>();
    await _deleteIfRegistered<WebRTCManager>();
  }

  void _scheduleDeferredTasks() {
    if (_deferredTasksScheduled) return;
    _deferredTasksScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 800), () {
        if (CapabilityDetector.hasNativeUpdateSupport() &&
            Zap.isRegistered<TransferLogFileService>()) {
          unawaited(Zap.find<TransferLogFileService>().init().catchError((e) {
            Zap.log('TransferLogFileService init error: $e');
            return Zap.find<TransferLogFileService>();
          }));
        }

        if (CapabilityDetector.hasNotificationSupport() &&
            Zap.isRegistered<NotificationService>()) {
          final notificationService = Zap.find<NotificationService>();
          unawaited(notificationService.init().catchError((e) {
            Zap.log('NotificationService init error: $e');
            return notificationService;
          }));
        }

        if (CapabilityDetector.hasShareHandlerSupport() &&
            Zap.isRegistered<ShareService>()) {
          Zap.find<ShareService>();
        }
      });
    });
  }

  /// Builds only when missing: a transport registers its cancel route when
  /// constructed, so a discarded duplicate must never be built.
  void _putIfMissing<T>(T Function() create, {bool permanent = false}) {
    if (!Zap.isRegistered<T>()) {
      Zap.put<T>(create(), permanent: permanent);
    }
  }

  void _lazyPutIfMissing<T>(T Function() builder, {bool fenix = false}) {
    if (!Zap.isRegistered<T>()) {
      Zap.lazyPut<T>(builder, fenix: fenix);
    }
  }

  static Future<void> _deleteIfRegistered<T>() async {
    if (Zap.isRegistered<T>()) {
      await Zap.delete<T>(force: true);
    }
  }
}
