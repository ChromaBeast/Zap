part of 'auth_service.dart';

extension AuthServiceSessionInvalidation on AuthService {
  void _invalidateSessionProviders() {
    final ctx = Zap.context;
    if (ctx == null) return;

    final container = ProviderScope.containerOf(ctx, listen: false);

    // Force a clean rebuild of authenticated and shell-scoped providers
    // after explicit Zap dependency teardown during sign-out.
    container.invalidate(appShellServicesProvider);
    container.invalidate(authenticatedSessionServicesProvider);

    container.invalidate(friendsServiceProvider);
    container.invalidate(friendsStateProvider);
    container.invalidate(historyServiceProvider);
    container.invalidate(historyStateProvider);
    container.invalidate(friendShareRuntimeServiceProvider);
    container.invalidate(friendShareWorkflowProvider);
    container.invalidate(remoteShareWorkflowProvider);
    container.invalidate(localShareWorkflowProvider);
    container.invalidate(mainShellStateProvider);
    container.invalidate(smartTransferCoordinatorProvider);
    container.invalidate(transferWorkflowWarmupServiceProvider);
    container.invalidate(profileStateProvider);
    container.invalidate(accountDeletionServiceProvider);
    container.invalidate(userDataExportServiceProvider);
    container.invalidate(profileServicesProvider);

    container.invalidate(webRtcManagerProvider);
    container.invalidate(localNearbyServiceProvider);
    container.invalidate(lanDirectTransportServiceProvider);
    container.invalidate(lanDiscoveryServiceProvider);
    container.invalidate(nearbyNativeTransportServiceProvider);
    container.invalidate(deviceServiceProvider);
    container.invalidate(transferAutomationServiceProvider);
    container.invalidate(transferFeatureFlagsServiceProvider);
    container.invalidate(receivePreferencesServiceProvider);
    container.invalidate(sendTargetPreferencesServiceProvider);
    container.invalidate(storageHealthServiceProvider);
    container.invalidate(transferRecoveryServiceProvider);
    container.invalidate(transferHistoryMetadataServiceProvider);
    container.invalidate(transferLogFileServiceProvider);
    container.invalidate(transferTelemetryServiceProvider);
    container.invalidate(transferOrchestrationServiceProvider);
    container.invalidate(directTransferServiceProvider);
    container.invalidate(transferTransportOverrideServiceProvider);
    container.invalidate(transferSessionReservationServiceProvider);
    container.invalidate(notificationServiceProvider);
    container.invalidate(systemNoticeServiceProvider);
    container.invalidate(shareServiceProvider);
    container.invalidate(transferSessionServiceProvider);
    container.invalidate(transferRequestServiceProvider);
    container.invalidate(transferProgressServiceProvider);
    container.invalidate(incomingTransferWorkflowServiceProvider);
    container.invalidate(remoteSendWorkflowServiceProvider);
    container.invalidate(qrModuleManagerProvider);
  }
}
