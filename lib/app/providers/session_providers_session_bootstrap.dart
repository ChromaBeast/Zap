part of 'session_providers.dart';

@Riverpod(keepAlive: true)
LocalNearbyService localNearbyService(Ref ref) {
  ref
    ..watch(authServiceProvider)
    ..watch(deviceServiceProvider)
    ..watch(secureStorageServiceProvider);
  final service = registeredAppResource<LocalNearbyService>(
    ref,
    () => LocalNearbyService(cancelRouter: _cancelRouter),
  );
  return service;
}

@Riverpod(keepAlive: true)
void authenticatedSessionServices(Ref ref) {
  Zap.log('Auth lifecycle: authenticated-session services bootstrap');
  final feedback = ref.watch(transferFeedbackServiceProvider);
  ref
    ..watch(webRtcManagerProvider)
    ..watch(deviceServiceProvider)
    ..watch(transferSessionServiceProvider)
    ..watch(transferSessionReservationServiceProvider)
    ..watch(transferTransportOverrideServiceProvider)
    ..watch(transferFeatureFlagsServiceProvider)
    ..watch(receivePreferencesServiceProvider)
    ..watch(sendTargetPreferencesServiceProvider)
    ..watch(transferAutomationServiceProvider)
    ..watch(transferHistoryMetadataServiceProvider)
    ..watch(transferRecoveryServiceProvider)
    ..watch(storageHealthServiceProvider)
    ..watch(transferLogFileServiceProvider)
    ..watch(transferTelemetryServiceProvider)
    ..watch(transferOrchestrationServiceProvider)
    ..watch(directTransferServiceProvider)
    ..watch(transferRequestServiceProvider)
    ..watch(transferProgressServiceProvider)
    ..watch(incomingTransferWorkflowServiceProvider)
    ..watch(remoteSendWorkflowServiceProvider)
    ..watch(qrModuleManagerProvider)
    ..watch(notificationServiceProvider)
    ..watch(shareServiceProvider);

  if (CapabilityDetector.hasLanTransportSupport()) {
    ref
      ..watch(lanDirectTransportServiceProvider)
      ..watch(lanDiscoveryServiceProvider)
      ..watch(smartTransferRoutePlannerProvider);
  }
  if (CapabilityDetector.hasNearbyDiscoverySupport()) {
    ref
      ..watch(nearbyNativeTransportServiceProvider)
      ..watch(localNearbyServiceProvider);
  }
  // Feedback follows the transports' rows, so it fires off-screen too.
  registeredAppResource<TransferFeedbackCoordinator>(
    ref,
    () => TransferFeedbackCoordinator(
      sources: activeTransferFeedbackSources(),
      feedback: () => feedback,
    ),
  );

  _scheduleSessionDeferredTasks(ref);
}

void _scheduleSessionDeferredTasks(Ref ref) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (!ref.mounted) return;
      if (CapabilityDetector.hasNativeUpdateSupport()) {
        final logFile = ref.read(transferLogFileServiceProvider);
        unawaited(logFile.init().catchError((Object error) {
          Zap.log('TransferLogFileService init error: $error');
          return logFile;
        }));
      }

      if (CapabilityDetector.hasNotificationSupport()) {
        final notificationService = ref.read(notificationServiceProvider);
        unawaited(notificationService.init().catchError((Object error) {
          Zap.log('NotificationService init error: $error');
          return notificationService;
        }));
      }

      if (CapabilityDetector.hasShareHandlerSupport()) {
        ref.read(shareServiceProvider);
      }
    });
  });
}
