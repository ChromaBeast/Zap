part of '../notification_service.dart';

extension NotificationServiceCleanup on NotificationService {
  void _disposeTransferNotificationAnimations() {
    for (final timer in _transferProgressFlushTimers.values) {
      timer.cancel();
    }
    _transferProgressFlushTimers.clear();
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
    _requestUiGeneration++;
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

  /// Progress and request notifications from a previous run are stale (the
  /// transfer or request died with it). Finished results stay so people can
  /// still see what arrived.
  Future<void> _sweepStaleNotifications() async {
    try {
      if (defaultTargetPlatform != TargetPlatform.android) {
        await _localNotifications.cancelAll();
        return;
      }
      final active = await _localNotifications
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>()
              ?.getActiveNotifications() ??
          const <ActiveNotification>[];
      for (final notification in active) {
        final id = notification.id;
        // Live and background posts may belong to a receive that is still
        // running in the background isolate.
        if (id == null ||
            const <String>{
              ZapNotificationChannels.results,
              ZapNotificationChannels.live,
              ZapNotificationChannels.background,
            }.contains(notification.channelId)) {
          continue;
        }
        await _localNotifications.cancel(id: id, tag: notification.tag);
      }
    } catch (e) {
      Zap.log('NotificationService: Startup sweep error: $e');
    }
  }
}
