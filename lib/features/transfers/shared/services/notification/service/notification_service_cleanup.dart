part of '../notification_service.dart';

extension NotificationServiceCleanup on NotificationService {
  void _disposeTransferNotificationAnimations() {
    for (final timer in _transferNotificationAnimationTimers.values) {
      timer.cancel();
    }
    _transferNotificationAnimationTimers.clear();
  }

  void _cancelMessageSubscriptions() {
    unawaited(_foregroundMessageSubscription?.cancel());
    unawaited(_openedAppMessageSubscription?.cancel());
    unawaited(_tokenRefreshSubscription?.cancel());
    _foregroundMessageSubscription = null;
    _openedAppMessageSubscription = null;
    _tokenRefreshSubscription = null;
  }

  void _cancelAllAutoDismissTimers() {
    for (final timer in _autoDismissTimers.values) {
      timer.cancel();
    }
    _autoDismissTimers.clear();
  }

  /// Cleanup method to be called on logout or service teardown
  void cleanup() {
    _cancelMessageSubscriptions();
    _isInitialized = false;
    _initializing = null;
    _cachedToken = null;
    _notificationIdsByKey.clear();
    _pendingTransferRequestKeys.clear();
    _suppressedTransferRequestUi.clear();
    _recentTransferRequestPayloads.clear();
    _disposeTransferNotificationAnimations();
    _cancelAllAutoDismissTimers();
    _transferNotificationsById.clear();
    _lastTransferNotificationPostTimeMs.clear();
    _activeLiveTransferIds.clear();
    for (final n in _desktopNotificationsById.values) {
      try {
        n.close();
        n.destroy();
      } catch (_) {}
    }
    _desktopNotificationsById.clear();
    if (!_skipPlatformInitializationForTesting && !kIsWeb) {
      unawaited(_localNotifications.cancelAll());
    }
    _liveUpdateCapability = _LiveUpdateCapability.unknown;
    Zap.log('NotificationService: Cleaned up');
  }
}
