import 'dart:async';

import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_route_planner.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';

part 'direct_transfer_service_internal.dart';

class DirectTransferService extends GetxService {
  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferSessionService _sessionService;
  final DirectTransferWebRTCClient _webRTCClient;
  final TransferTransportOverrideService _transportOverrideService;
  Timer? _warmConnectionTimer;
  WarmDirectTransferConnection? _warmConnection;

  DirectTransferService({
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
    WebRTCManager? webRTCManager,
    DirectTransferWebRTCClient? webRTCClient,
    TransferTransportOverrideService? transportOverrideService,
  })  : _authService = authService ?? Get.find<AuthService>(),
        _deviceService = deviceService ?? Get.find<DeviceService>(),
        _sessionService = sessionService ?? Get.find<TransferSessionService>(),
        _webRTCClient = webRTCClient ??
            WebRTCDirectTransferClient(webRTCManager ?? WebRTCManager.to),
        _transportOverrideService = transportOverrideService ??
            Get.find<TransferTransportOverrideService>();

  @override
  void onClose() {
    final warmConnection = _warmConnection;
    if (warmConnection != null) {
      unawaited(closeConnection(
        connection: warmConnection.connection,
        reason: 'service_disposed',
      ));
    }
    _warmConnectionTimer?.cancel();
    super.onClose();
  }

  Future<DirectTransferConnection> connectToTarget({
    required DirectTransferTarget target,
    required DirectTransferStatusCallback onStatus,
    DirectTransferEventCallback? onEvent,
  }) async {
    final warmConnection = await _tryReuseWarmConnection(target, onEvent);
    if (warmConnection != null) {
      return warmConnection;
    }

    await _deviceService.refreshNetworkContext(syncToDatabase: false);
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
    final routePlanFuture = resolveDirectTransferRoutePlan(
      target: target,
      authService: _authService,
      deviceService: _deviceService,
      overrideMode: _transportOverrideService.overrideMode,
    ).then((plan) {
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
    final sessionResultFuture = _createSessionResult(
      target: target,
      senderDeviceId: myDeviceId,
      stopwatch: sessionStopwatch,
      onEvent: onEvent,
    );
    final results = await Future.wait<dynamic>([
      routePlanFuture,
      sessionResultFuture,
    ]);
    final routePlan = results[0] as DirectTransferRoutePlan;
    final sessionResult = results[1] as TransferSessionCreateResult;
    final attempts = buildDirectTransferAttempts(
      routePlan: routePlan,
      overrideMode: _transportOverrideService.overrideMode,
    );

    Object? lastError;
    for (final attempt in attempts) {
      try {
        onStatus(attempt.status);
        return await _connectAttempt(
          target: target,
          sessionResult: sessionResult,
          routePlan: routePlan,
          attempt: attempt,
          onEvent: onEvent,
        );
      } catch (error) {
        lastError = error;
        await _webRTCClient.closeTransferSession(
          transferSessionId: sessionResult.transferId,
          reason: 'attempt_failed',
          preserveTransferSlot: true,
        );
      }
    }
    throw lastError ?? TimeoutException('Connection timed out. Please retry.');
  }
}
