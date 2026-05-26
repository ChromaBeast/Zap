import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/bindings/authenticated_transfer_workflow_adapters.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/share/share_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_planner.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_service.dart';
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
import 'package:zap/features/transfers/shared/services/transfer/transfer_feature_flags_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/incoming_transfer_workflow_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

part 'session_providers.g.dart';

@Riverpod(keepAlive: true)
WebRTCManager webRtcManager(Ref ref) {
  final service = registeredAppResource<WebRTCManager>(WebRTCManager.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
DeviceService deviceService(Ref ref) {
  ref.watch(webRtcManagerProvider);
  final service = registeredAppResource<DeviceService>(DeviceService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferSessionService transferSessionService(Ref ref) {
  final service =
      registeredAppResource<TransferSessionService>(TransferSessionService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferSessionReservationService transferSessionReservationService(Ref ref) {
  final service = registeredAppResource<TransferSessionReservationService>(
    TransferSessionReservationService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferTransportOverrideService transferTransportOverrideService(Ref ref) {
  final service = registeredAppResource<TransferTransportOverrideService>(
    TransferTransportOverrideService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferFeatureFlagsService transferFeatureFlagsService(Ref ref) {
  final service = registeredAppResource<TransferFeatureFlagsService>(
    TransferFeatureFlagsService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
ReceivePreferencesService receivePreferencesService(Ref ref) {
  final service = registeredAppResource<ReceivePreferencesService>(
      ReceivePreferencesService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
SendTargetPreferencesService sendTargetPreferencesService(Ref ref) {
  final service = registeredAppResource<SendTargetPreferencesService>(
    SendTargetPreferencesService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
SendSchedulePresetService sendSchedulePresetService(Ref ref) {
  final service = registeredAppResource<SendSchedulePresetService>(
      SendSchedulePresetService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferAutomationService transferAutomationService(Ref ref) {
  ref.watch(deviceServiceProvider);
  final service = registeredAppResource<TransferAutomationService>(
      TransferAutomationService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferHistoryMetadataService transferHistoryMetadataService(Ref ref) {
  final service = registeredAppResource<TransferHistoryMetadataService>(
    TransferHistoryMetadataService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferRecoveryService transferRecoveryService(Ref ref) {
  final service = registeredAppResource<TransferRecoveryService>(
      TransferRecoveryService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
StorageHealthService storageHealthService(Ref ref) {
  final service =
      registeredAppResource<StorageHealthService>(StorageHealthService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferLogFileService transferLogFileService(Ref ref) {
  final service =
      registeredAppResource<TransferLogFileService>(TransferLogFileService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferTelemetryService transferTelemetryService(Ref ref) {
  final service = registeredAppResource<TransferTelemetryService>(
      TransferTelemetryService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferOrchestrationService transferOrchestrationService(Ref ref) {
  ref
    ..watch(authServiceProvider)
    ..watch(transferRequestServiceProvider)
    ..watch(directTransferServiceProvider);
  final service = registeredAppResource<TransferOrchestrationService>(
    TransferOrchestrationService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
DirectTransferService directTransferService(Ref ref) {
  final service =
      registeredAppResource<DirectTransferService>(DirectTransferService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
LanDirectTransportService lanDirectTransportService(Ref ref) {
  final service = registeredAppResource<LanDirectTransportService>(
    LanDirectTransportService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
LanDiscoveryService lanDiscoveryService(Ref ref) {
  final service =
      registeredAppResource<LanDiscoveryService>(LanDiscoveryService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
NearbyNativeTransportService nearbyNativeTransportService(Ref ref) {
  final service = registeredAppResource<NearbyNativeTransportService>(
    NearbyNativeTransportService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
SmartTransferRoutePlanner smartTransferRoutePlanner(Ref ref) {
  final authService = ref.watch(authServiceProvider);
  final deviceService = ref.watch(deviceServiceProvider);
  final localNearbyService = ref.watch(localNearbyServiceProvider);
  final lanDiscoveryService = ref.watch(lanDiscoveryServiceProvider);
  final lanDirectTransportService = ref.watch(lanDirectTransportServiceProvider);
  final nearbyNativeTransportService =
      ref.watch(nearbyNativeTransportServiceProvider);
  final service = registeredAppResource<SmartTransferRoutePlanner>(
    () => SmartTransferRoutePlanner(
      authService: authService,
      deviceService: deviceService,
      localNearbyService: localNearbyService,
      lanDiscoveryService: lanDiscoveryService,
      lanDirectTransportService: lanDirectTransportService,
      nearbyNativeTransportService: nearbyNativeTransportService,
    ),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferRequestService transferRequestService(Ref ref) {
  final service =
      registeredAppResource<TransferRequestService>(TransferRequestService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
TransferProgressService transferProgressService(Ref ref) {
  final service = registeredAppResource<TransferProgressService>(
      TransferProgressService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
IncomingTransferWorkflowService incomingTransferWorkflowService(Ref ref) {
  final requestService = ref.watch(transferRequestServiceProvider);
  final service = registeredAppResource<IncomingTransferWorkflowService>(
    () => buildAuthenticatedIncomingTransferWorkflowService(
      requestService: requestService,
    ),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
RemoteSendWorkflowService remoteSendWorkflowService(Ref ref) {
  ref.watch(transferRequestServiceProvider);
  final service = registeredAppResource<RemoteSendWorkflowService>(
    buildAuthenticatedRemoteSendWorkflowService,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
QRModuleManager qrModuleManager(Ref ref) {
  final service = registeredAppResource<QRModuleManager>(QRModuleManager.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
NotificationService notificationService(Ref ref) {
  final service =
      registeredAppResource<NotificationService>(NotificationService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
ShareService shareService(Ref ref) {
  final service = registeredAppResource<ShareService>(ShareService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
LocalNearbyService localNearbyService(Ref ref) {
  ref
    ..watch(authServiceProvider)
    ..watch(deviceServiceProvider)
    ..watch(secureStorageServiceProvider);
  final service =
      registeredAppResource<LocalNearbyService>(LocalNearbyService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
void authenticatedSessionServices(Ref ref) {
  Zap.log('Auth lifecycle: authenticated-session services bootstrap');
  ref
    ..watch(webRtcManagerProvider)
    ..watch(deviceServiceProvider)
    ..watch(transferSessionServiceProvider)
    ..watch(transferSessionReservationServiceProvider)
    ..watch(transferTransportOverrideServiceProvider)
    ..watch(transferFeatureFlagsServiceProvider)
    ..watch(receivePreferencesServiceProvider)
    ..watch(sendTargetPreferencesServiceProvider)
    ..watch(sendSchedulePresetServiceProvider)
    ..watch(transferAutomationServiceProvider)
    ..watch(transferHistoryMetadataServiceProvider)
    ..watch(transferRecoveryServiceProvider)
    ..watch(storageHealthServiceProvider)
    ..watch(transferLogFileServiceProvider)
    ..watch(transferTelemetryServiceProvider)
    ..watch(transferOrchestrationServiceProvider)
    ..watch(directTransferServiceProvider)
    ..watch(lanDirectTransportServiceProvider)
    ..watch(lanDiscoveryServiceProvider)
    ..watch(nearbyNativeTransportServiceProvider)
    ..watch(localNearbyServiceProvider)
    ..watch(smartTransferRoutePlannerProvider)
    ..watch(transferRequestServiceProvider)
    ..watch(transferProgressServiceProvider)
    ..watch(incomingTransferWorkflowServiceProvider)
    ..watch(remoteSendWorkflowServiceProvider)
    ..watch(qrModuleManagerProvider)
    ..watch(notificationServiceProvider)
    ..watch(shareServiceProvider);

  _scheduleSessionDeferredTasks(ref);
}

void _scheduleSessionDeferredTasks(Ref ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      final logFile = ref.read(transferLogFileServiceProvider);
      unawaited(logFile.init().catchError((Object error) {
        Zap.log('TransferLogFileService init error: $error');
        return logFile;
      }));

      final notificationService = ref.read(notificationServiceProvider);
      unawaited(notificationService.init().catchError((Object error) {
        Zap.log('NotificationService init error: $error');
        return notificationService;
      }));

      ref.read(shareServiceProvider);
    });
  });
}
