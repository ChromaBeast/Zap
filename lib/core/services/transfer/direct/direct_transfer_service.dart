import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/core/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/core/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/core/services/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/core/services/webrtc/webrtc_manager.dart';

class DirectTransferService extends GetxService {
  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferSessionService _sessionService;
  final WebRTCManager _webRTCManager;
  final TransferTransportOverrideService _transportOverrideService;

  DirectTransferService({
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
    WebRTCManager? webRTCManager,
    TransferTransportOverrideService? transportOverrideService,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>(),
        _webRTCManager = webRTCManager ?? WebRTCManager.to,
        _transportOverrideService =
            transportOverrideService ??
                Get.find<TransferTransportOverrideService>();

  Future<DirectTransferConnection> connectToTarget({
    required DirectTransferTarget target,
    required DirectTransferStatusCallback onStatus,
    DirectTransferEventCallback? onEvent,
  }) async {
    final myDeviceId = _deviceService.currentDeviceId;
    if (myDeviceId == null || myDeviceId.isEmpty) {
      throw StateError('Device not ready');
    }

    final sessionResult = await _sessionService.createSessionResult(
      recipientUid: target.recipientUid,
      recipientDeviceId: target.recipientDeviceId,
      senderDeviceId: myDeviceId,
    );

    final routePlan = await resolveRoutePlan(target);
    final sessionId = sessionResult.transferId;
    onEvent?.call(
      'session_created',
      data: {
        'sessionId': sessionId,
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'senderDeviceId': myDeviceId,
        'sameLocalNetwork': routePlan.sameLocalNetwork,
        'allowPrivateHostCandidates': routePlan.allowPrivateHostCandidates,
        'effectivePreference': routePlan.effectivePreference.name,
      },
    );

    final attempts =
        WebRTCConnectionStrategy.attemptsFor(routePlan.effectivePreference);
    for (var i = 0; i < attempts.length; i += 1) {
      final attempt = attempts[i];
      if (i == 0) {
        onStatus(attempt.waitingStatus);
      } else {
        final previousAttempt = attempts[i - 1];
        onEvent?.call(
          'webrtc_wait_timeout',
          data: {
            'sessionId': sessionId,
            'forceRelay': previousAttempt.forceRelay,
          },
        );
        onStatus(
          previousAttempt.retryStatus,
          detail: previousAttempt.retryDetail,
        );
      }

      await _webRTCManager.waitForConnectionSlot(
        transferSessionId: sessionId,
        timeoutSeconds: 90,
      );
      await _webRTCManager.startConnection(
        target.recipientDeviceId,
        targetUserId: target.recipientUid,
        transferSessionId: sessionId,
        forceRelay: attempt.forceRelay,
        allowPrivateHostCandidates: routePlan.allowPrivateHostCandidates,
      );
      onEvent?.call(
        'webrtc_wait_started',
        data: {
          'sessionId': sessionId,
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'forceRelay': attempt.forceRelay,
        },
      );

      try {
        await _webRTCManager.waitUntilConnected(
          timeoutSeconds: 45,
          transferSessionId: sessionId,
        );
        onEvent?.call(
          'webrtc_connected',
          data: {
            'sessionId': sessionId,
            'forceRelay': attempt.forceRelay,
          },
        );
        return DirectTransferConnection(
          sessionId: sessionId,
          sameLocalNetwork: routePlan.sameLocalNetwork,
          allowPrivateHostCandidates: routePlan.allowPrivateHostCandidates,
          effectivePreference: routePlan.effectivePreference,
          sessionResult: sessionResult,
        );
      } on TimeoutException {
        if (i == attempts.length - 1) {
          onEvent?.call(
            'webrtc_wait_timeout',
            data: {
              'sessionId': sessionId,
              'forceRelay': attempt.forceRelay,
            },
          );
          throw TimeoutException('Connection timed out. Please retry.');
        }
      }
    }

    throw TimeoutException('Connection timed out. Please retry.');
  }

  Future<DirectTransferRoutePlan> resolveRoutePlan(
    DirectTransferTarget target,
  ) async {
    final sameLocalNetwork = await _resolveSameLocalNetwork(target);
    return resolveRoutePlanFor(
      preference: target.preference,
      sameLocalNetwork: sameLocalNetwork,
      overrideMode: _transportOverrideService.overrideMode,
    );
  }

  Future<bool> _resolveSameLocalNetwork(DirectTransferTarget target) async {
    if (target.sameLocalNetworkHint != null) {
      return target.sameLocalNetworkHint!;
    }

    final myUid = _authService.currentUser?.uid;
    if (myUid != null && myUid == target.recipientUid) {
      final targetDevice = await _deviceService.fetchDeviceForUser(
        target.recipientUid,
        target.recipientDeviceId,
      );
      return _deviceService.isLikelySameLocalNetwork(targetDevice);
    }

    return false;
  }

  static DirectTransferRoutePlan resolveRoutePlanFor({
    required DirectTransferPreference preference,
    required bool sameLocalNetwork,
    required TransferTransportOverride overrideMode,
  }) {
    switch (overrideMode) {
      case TransferTransportOverride.forceDirect:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: sameLocalNetwork,
          effectivePreference: WebRTCTransportPreference.preferDirect,
        );
      case TransferTransportOverride.forceRelay:
        return const DirectTransferRoutePlan(
          sameLocalNetwork: false,
          allowPrivateHostCandidates: false,
          effectivePreference: WebRTCTransportPreference.preferRelay,
        );
      case TransferTransportOverride.auto:
        break;
    }

    switch (preference) {
      case DirectTransferPreference.preferDirect:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: sameLocalNetwork,
          effectivePreference: WebRTCTransportPreference.preferDirect,
        );
      case DirectTransferPreference.preferRelay:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: false,
          effectivePreference: WebRTCTransportPreference.preferRelay,
        );
      case DirectTransferPreference.auto:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: sameLocalNetwork,
          effectivePreference: sameLocalNetwork
              ? WebRTCTransportPreference.preferDirect
              : WebRTCTransportPreference.preferRelay,
        );
    }
  }
}
