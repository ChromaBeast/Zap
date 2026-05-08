import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_route_planner.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

part 'direct_transfer_service_internal.dart';
part 'direct_transfer_service_internal_connect.dart';

class DirectTransferService extends AppResource {
  static const Duration _defaultWarmIdleWindow = Duration(seconds: 60);
  static const Duration _routeCacheTtl = Duration(minutes: 10);

  final AuthService _authService;
  final DeviceService _deviceService;
  final TransferSessionReservationService _sessionReservationService;
  final DirectTransferWebRTCClient _webRTCClient;
  final TransferTransportOverrideService _transportOverrideService;
  Timer? _warmConnectionTimer;
  WarmDirectTransferConnection? _warmConnection;
  final Map<String, DirectTransferRouteCacheEntry> _routeCache = {};

  DirectTransferService({
    AuthService? authService,
    DeviceService? deviceService,
    TransferSessionService? sessionService,
    TransferSessionReservationService? sessionReservationService,
    WebRTCManager? webRTCManager,
    DirectTransferWebRTCClient? webRTCClient,
    TransferTransportOverrideService? transportOverrideService,
  })  : _authService = authService ?? AppResources.find<AuthService>(),
        _deviceService = deviceService ?? AppResources.find<DeviceService>(),
        _sessionReservationService = sessionReservationService ??
            AppResources.find<TransferSessionReservationService>(),
        _webRTCClient = webRTCClient ??
            WebRTCDirectTransferClient(webRTCManager ?? WebRTCManager.to),
        _transportOverrideService = transportOverrideService ??
            AppResources.find<TransferTransportOverrideService>();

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
    _routeCache.clear();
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

    final myDeviceId = _deviceService.currentDeviceId;
    if (myDeviceId == null || myDeviceId.isEmpty) {
      throw StateError('Device not ready');
    }

    final sessionStopwatch = Stopwatch()..start();
    onEvent?.call(
      'session_create_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
      },
    );
    final sessionResultFuture = _createSessionResult(
      target: target,
      senderDeviceId: myDeviceId,
      stopwatch: sessionStopwatch,
      onEvent: onEvent,
    );
    final sessionResult = await sessionResultFuture;
    final networkHintHash = sessionResult.sessionRecord?.networkHintHash ??
        _deviceService.currentNetworkHintHash;
    final cacheKey =
        _routeCacheKeyFor(target, networkHintHash: networkHintHash);
    final hadCachedEntry = _routeCache.containsKey(cacheKey);
    final cachedEntry = _cachedRouteEntryFor(
      target,
      networkHintHash: networkHintHash,
    );

    if (cachedEntry != null) {
      onEvent?.call(
        'route_cache_hit',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'cachedAt': cachedEntry.recordedAt.toIso8601String(),
          'sameLocalNetwork': cachedEntry.sameLocalNetwork,
          'connectionProfile': cachedEntry.connectionProfile.name,
          'effectivePreference': cachedEntry.effectivePreference.name,
          'forceRelay': cachedEntry.forceRelay,
          'networkHintHash': cachedEntry.networkHintHash,
        },
      );
      try {
        return await _connectUsingPlan(
          target: target,
          sessionResult: sessionResult,
          routePlan: cachedEntry.routePlan,
          attempts: buildDirectTransferAttemptsForPlan(
            routePlan: cachedEntry.routePlan,
            overrideMode: _transportOverrideService.overrideMode,
            cachedEntry: cachedEntry,
          ),
          networkHintHash: networkHintHash,
          onStatus: onStatus,
          onEvent: onEvent,
        );
      } catch (error) {
        _routeCache.remove(cacheKey);
        onEvent?.call(
          'route_cache_stale',
          data: {
            'targetUid': target.recipientUid,
            'targetDeviceId': target.recipientDeviceId,
            'error': error.toString(),
          },
        );
        onEvent?.call(
          'route_cache_miss',
          data: {
            'targetUid': target.recipientUid,
            'targetDeviceId': target.recipientDeviceId,
            'reason': 'stale_after_hit',
          },
        );
      }
    } else if (target.preference == DirectTransferPreference.auto) {
      onEvent?.call(
        'route_cache_miss',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'reason': hadCachedEntry ? 'expired' : 'empty',
        },
      );
    } else {
      onEvent?.call(
        'route_cache_miss',
        data: {
          'targetUid': target.recipientUid,
          'targetDeviceId': target.recipientDeviceId,
          'reason': 'preference_override',
        },
      );
    }

    await _deviceService.refreshNetworkContext(syncToDatabase: false);
    final routePlanStopwatch = Stopwatch()..start();
    onEvent?.call(
      'route_plan_started',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'preference': target.preference.name,
      },
    );
    final routePlan = await resolveDirectTransferRoutePlan(
      target: target,
      authService: _authService,
      deviceService: _deviceService,
      overrideMode: _transportOverrideService.overrideMode,
    );
    routePlanStopwatch.stop();
    onEvent?.call(
      'route_plan_resolved',
      data: {
        'targetUid': target.recipientUid,
        'targetDeviceId': target.recipientDeviceId,
        'sameLocalNetwork': routePlan.sameLocalNetwork,
        'allowPrivateHostCandidates': routePlan.allowPrivateHostCandidates,
        'effectivePreference': routePlan.effectivePreference.name,
        'connectionProfile': routePlan.connectionProfile.name,
        'elapsedMs': routePlanStopwatch.elapsedMilliseconds,
      },
    );
    final attempts = buildDirectTransferAttemptsForPlan(
      routePlan: routePlan,
      overrideMode: _transportOverrideService.overrideMode,
    );
    return _connectUsingPlan(
      target: target,
      sessionResult: sessionResult,
      routePlan: routePlan,
      attempts: attempts,
      networkHintHash: networkHintHash,
      onStatus: onStatus,
      onEvent: onEvent,
    );
  }

  bool hasReusableWarmConnection(DirectTransferTarget target) {
    final warmConnection = _warmConnection;
    if (warmConnection == null || warmConnection.isExpired) {
      return false;
    }
    return warmConnection.target.recipientUid == target.recipientUid &&
        warmConnection.target.recipientDeviceId == target.recipientDeviceId;
  }
}
