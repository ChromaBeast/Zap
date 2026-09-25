part of '../notification_service.dart';

const MethodChannel _liveUpdatesChannel = MethodChannel('zap/live_updates');

enum _LiveUpdateCapability {
  unknown,
  supported,
  unsupported,
}

extension NotificationServiceLiveUpdates on NotificationService {
  Future<bool> _canUseAndroidLiveUpdates() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      return false;
    }
    if (_liveUpdateCapability == _LiveUpdateCapability.supported) {
      return true;
    }
    if (_liveUpdateCapability == _LiveUpdateCapability.unsupported) {
      return false;
    }

    try {
      final supported = await _liveUpdatesChannel.invokeMethod<bool>(
            'canPostPromotedNotifications',
          ) ??
          false;
      _liveUpdateCapability = supported
          ? _LiveUpdateCapability.supported
          : _LiveUpdateCapability.unsupported;
      return supported;
    } catch (error) {
      Zap.log('NotificationService: Live updates unavailable: $error');
      _liveUpdateCapability = _LiveUpdateCapability.unsupported;
      return false;
    }
  }

  Future<void> openPromotedNotificationSettings() async {
    if (defaultTargetPlatform != TargetPlatform.android || kIsWeb) {
      return;
    }
    try {
      await _liveUpdatesChannel
          .invokeMethod<void>('openPromotedNotificationSettings');
    } catch (error) {
      Zap.log(
          'NotificationService: Failed to open promoted notification settings: $error');
    }
  }

  Future<bool> _upsertAndroidLiveTransferNotification({
    required _TransferNotificationState state,
    required _ResolvedTransferNotificationAppearance appearance,
  }) async {
    if (!await _canUseAndroidLiveUpdates()) {
      return false;
    }

    final progressPercent = state.progress == null
        ? null
        : (state.progress!.clamp(0.0, 1.0) * 100).round();

    final payload = LiveTransferNotificationPayload(
      transferId: state.transferId,
      title: state.title,
      body: appearance.progressText,
      progressPercent: progressPercent,
      indeterminate: appearance.usesIndeterminateProgress && state.ongoing,
      ongoing: state.ongoing,
      shortCriticalText: _buildShortCriticalText(
        progressPercent: progressPercent,
        stage: state.stage,
      ),
      whenEpochMs: state.timestampMs,
    ).toMap();

    try {
      if (state.stage == TransferNotificationStage.completed) {
        _activeLiveTransferIds.remove(state.transferId);
        await _liveUpdatesChannel.invokeMethod<void>(
            'completeLiveTransfer', payload);
      } else if (state.stage == TransferNotificationStage.failed ||
          state.stage == TransferNotificationStage.cancelled) {
        _activeLiveTransferIds.remove(state.transferId);
        await _liveUpdatesChannel.invokeMethod<void>(
            'failLiveTransfer', payload);
      } else {
        _activeLiveTransferIds.add(state.transferId);
        await _liveUpdatesChannel.invokeMethod<void>(
            'upsertLiveTransfer', payload);
      }
      return true;
    } catch (error) {
      _activeLiveTransferIds.remove(state.transferId);
      Zap.log(
          'NotificationService: Failed to post Android live update: $error');
      _liveUpdateCapability = _LiveUpdateCapability.unsupported;
      return false;
    }
  }

  Future<void> _cancelAndroidLiveTransferNotification(String transferId) async {
    _activeLiveTransferIds.remove(transferId);
    if (!await _canUseAndroidLiveUpdates()) {
      return;
    }
    try {
      await _liveUpdatesChannel.invokeMethod<void>(
          'cancelLiveTransfer', transferId);
    } catch (error) {
      Zap.log(
          'NotificationService: Failed to cancel Android live update: $error');
    }
  }
}

String _buildShortCriticalText({
  required int? progressPercent,
  required TransferNotificationStage stage,
}) {
  if (progressPercent != null) {
    return '$progressPercent%';
  }

  return switch (stage) {
    TransferNotificationStage.preparing => 'Prep',
    TransferNotificationStage.connecting => 'Link',
    TransferNotificationStage.waiting => 'Wait',
    TransferNotificationStage.resuming => 'Resume',
    TransferNotificationStage.finalizing => 'Save',
    TransferNotificationStage.completed => 'Done',
    TransferNotificationStage.failed => 'Fail',
    TransferNotificationStage.cancelled => 'Stop',
    TransferNotificationStage.skipped => 'Skip',
    TransferNotificationStage.request => 'Req',
    _ => 'Live',
  };
}
