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
        _transportOverrideService = transportOverrideService ??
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

    final sessionStopwatch = Stopwatch()..start();
    final routePlanStopwatch = Stopwatch()..start();
    onEvent?.call(
      'session_create_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
      },
    );
    onEvent?.call(
      'route_plan_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'preference': target.preference.name,
      },
    );
    final sessionResultFuture = _sessionService
        .createSessionResult(
      recipientUid: target.recipientUid,
      recipientDeviceId: target.recipientDeviceId,
      senderDeviceId: myDeviceId,
    )
        .then((result) {
      sessionStopwatch.stop();
      onEvent?.call(
        'session_created',
        data: {
          'sessionId': result.transferId,
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'senderDeviceId': myDeviceId,
          'elapsedMs': sessionStopwatch.elapsedMilliseconds,
        },
      );
      return result;
    });
    final routePlanFuture = resolveRoutePlan(target).then((plan) {
      routePlanStopwatch.stop();
      onEvent?.call(
        'route_plan_resolved',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'sameLocalNetwork': plan.sameLocalNetwork,
          'allowPrivateHostCandidates': plan.allowPrivateHostCandidates,
          'effectivePreference': plan.effectivePreference.name,
          'connectionProfile': plan.connectionProfile.name,
          'elapsedMs': routePlanStopwatch.elapsedMilliseconds,
        },
      );
      return plan;
    });
    final sessionResult = await sessionResultFuture;
    final routePlan = await routePlanFuture;
    final sessionId = sessionResult.transferId;
    final forceRelay = _transportOverrideService.overrideMode ==
            TransferTransportOverride.forceRelay ||
        (_transportOverrideService.overrideMode ==
                TransferTransportOverride.auto &&
            target.preference == DirectTransferPreference.preferRelay);

    onStatus(
      forceRelay
          ? 'Connecting (relay)...'
          : routePlan.connectionProfile == WebRTCConnectionProfile.lanOptimized
              ? 'Connecting on local network...'
              : 'Connecting...',
    );

    final slotStopwatch = Stopwatch()..start();
    await _webRTCManager.waitForConnectionSlot(
      transferSessionId: sessionId,
      timeoutSeconds: 90,
    );
    slotStopwatch.stop();
    onEvent?.call(
      'webrtc_slot_acquired',
      data: {
        'sessionId': sessionId,
        'elapsedMs': slotStopwatch.elapsedMilliseconds,
      },
    );
    await _webRTCManager.startConnection(
      target.recipientDeviceId,
      targetUserId: target.recipientUid,
      transferSessionId: sessionId,
      forceRelay: forceRelay,
      allowPrivateHostCandidates: routePlan.allowPrivateHostCandidates,
      connectionProfile: routePlan.connectionProfile,
    );
    onEvent?.call(
      'webrtc_wait_started',
      data: {
        'sessionId': sessionId,
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'forceRelay': forceRelay,
        'connectionProfile': routePlan.connectionProfile.name,
      },
    );

    final connectStopwatch = Stopwatch()..start();
    try {
      await _webRTCManager.waitUntilConnected(
        timeoutSeconds: 45,
        transferSessionId: sessionId,
      );
      connectStopwatch.stop();
      onEvent?.call(
        'webrtc_connected',
        data: {
          'sessionId': sessionId,
          'forceRelay': forceRelay,
          'connectionProfile': routePlan.connectionProfile.name,
          'elapsedMs': connectStopwatch.elapsedMilliseconds,
        },
      );
      return DirectTransferConnection(
        sessionId: sessionId,
        sameLocalNetwork: routePlan.sameLocalNetwork,
        allowPrivateHostCandidates: routePlan.allowPrivateHostCandidates,
        effectivePreference: routePlan.effectivePreference,
        connectionProfile: routePlan.connectionProfile,
        sessionResult: sessionResult,
      );
    } on TimeoutException {
      connectStopwatch.stop();
      onEvent?.call(
        'webrtc_wait_timeout',
        data: {
          'sessionId': sessionId,
          'forceRelay': forceRelay,
          'connectionProfile': routePlan.connectionProfile.name,
          'elapsedMs': connectStopwatch.elapsedMilliseconds,
        },
      );
      throw TimeoutException('Connection timed out. Please retry.');
    }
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
          connectionProfile: sameLocalNetwork
              ? WebRTCConnectionProfile.lanOptimized
              : WebRTCConnectionProfile.balanced,
        );
      case TransferTransportOverride.forceRelay:
        return const DirectTransferRoutePlan(
          sameLocalNetwork: false,
          allowPrivateHostCandidates: false,
          effectivePreference: WebRTCTransportPreference.preferRelay,
          connectionProfile: WebRTCConnectionProfile.relayOptimized,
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
          connectionProfile: sameLocalNetwork
              ? WebRTCConnectionProfile.lanOptimized
              : WebRTCConnectionProfile.balanced,
        );
      case DirectTransferPreference.preferRelay:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: false,
          effectivePreference: WebRTCTransportPreference.preferRelay,
          connectionProfile: WebRTCConnectionProfile.relayOptimized,
        );
      case DirectTransferPreference.auto:
        return DirectTransferRoutePlan(
          sameLocalNetwork: sameLocalNetwork,
          allowPrivateHostCandidates: sameLocalNetwork,
          effectivePreference: sameLocalNetwork
              ? WebRTCTransportPreference.preferDirect
              : WebRTCTransportPreference.preferRelay,
          connectionProfile: sameLocalNetwork
              ? WebRTCConnectionProfile.lanOptimized
              : WebRTCConnectionProfile.relayOptimized,
        );
    }
  }
}
