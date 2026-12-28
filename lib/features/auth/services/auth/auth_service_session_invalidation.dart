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

/// Keeps local data (history, notices, preferences, secrets) with the account
/// it belongs to. Sign-out wipes it, but a session can also end without
/// sign-out, for example a browser session that expires or an account that is
/// disabled, so the next sign-in checks who owns what is stored.
extension AuthServiceLocalData on AuthService {
  static const _ownerKey = 'auth.local_data_owner_uid';

  /// Makes [user] the owner of the local data, wiping what another account
  /// left first. One at a time: several listeners see each auth event.
  Future<void> _claimLocalData(User? user) {
    if (!_ownsLocalData || user == null || user.isAnonymous) {
      return Future<void>.value();
    }
    final uid = user.uid;
    return _localDataClaim =
        _localDataClaim.then((_) => _claimLocalDataFor(uid));
  }

  Future<void> _claimLocalDataFor(String uid) async {
    if (_auth.currentUser?.uid != uid) return;
    try {
      final owner = GetStorage().read<String>(_ownerKey);
      if (owner == uid) return;
      if (owner != null) {
        Zap.log('Auth lifecycle: clearing data of the previous account');
        clearCurrentAccountHandleCache();
        await _wipeLocalSession();
        // That session never gave up its push token; replace it.
        await NotificationService.queueTokenRevocation();
      }
      // In memory at once; the disk write must not hold up the session.
      unawaited(GetStorage().write(_ownerKey, uid));
    } catch (e) {
      Zap.log('Error claiming local data: $e');
    }
  }
}
