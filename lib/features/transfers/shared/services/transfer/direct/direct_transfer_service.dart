import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_route_planner.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_connection_support.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_reservation_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/shared/services/device/device_service.dart';

part 'direct_transfer_service_internal.dart';
part 'direct_transfer_service_internal_connect.dart';
part 'direct_transfer_service_connect_flow.dart';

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
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>(),
        _sessionReservationService = sessionReservationService ??
            Zap.find<TransferSessionReservationService>(),
        _webRTCClient = webRTCClient ??
            WebRTCDirectTransferClient(webRTCManager ?? WebRTCManager.to),
        _transportOverrideService = transportOverrideService ??
            Zap.find<TransferTransportOverrideService>();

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
    bool allowLan = true,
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
    final sessionResultFuture = _startSessionCreate(
      target: target,
      senderDeviceId: myDeviceId,
      stopwatch: sessionStopwatch,
      onEvent: onEvent,
    );
    final speculativeHash = _deviceService.currentNetworkHintHash;
    final speculativeCachedEntry = _cachedRouteEntryFor(
      target,
      networkHintHash: speculativeHash,
    );

    final sessionResult = await sessionResultFuture;
    final friendLan = _friendLanConnection(
      target: target,
      allowLan: allowLan,
      sessionResult: sessionResult,
      sessionStopwatch: sessionStopwatch,
      onStatus: onStatus,
      onEvent: onEvent,
    );
    if (friendLan != null) return friendLan;
    final networkHintHash =
        sessionResult.sessionRecord?.networkHintHash ?? speculativeHash;
    final cacheKey =
        _routeCacheKeyFor(target, networkHintHash: networkHintHash);
    final hadCachedEntry = _routeCache.containsKey(cacheKey);
    final cachedEntry = networkHintHash == speculativeHash
        ? speculativeCachedEntry
        : _cachedRouteEntryFor(
            target,
            networkHintHash: networkHintHash,
          );

    final cachedConnection = await _tryCachedRoute(
      target: target,
      sessionResult: sessionResult,
      cachedEntry: cachedEntry,
      hadCachedEntry: hadCachedEntry,
      cacheKey: cacheKey,
      networkHintHash: networkHintHash,
      onStatus: onStatus,
      onEvent: onEvent,
    );
    if (cachedConnection != null) return cachedConnection;

    final routePlan = await _resolveRoutePlan(target, onEvent);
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

  /// A friend session on the same local network skips the internet route
  /// entirely; null when the peer is not reachable that way.
  DirectTransferConnection? _friendLanConnection({
    required DirectTransferTarget target,
    required bool allowLan,
    required TransferSessionCreateResult sessionResult,
    required Stopwatch sessionStopwatch,
    required DirectTransferStatusCallback onStatus,
    required DirectTransferEventCallback? onEvent,
  }) {
    final lanSecret = sessionResult.sessionRecord?.lanSecret;
    if (!(allowLan &&
        target.friendRequestId != null &&
        _transportOverrideService.overrideMode !=
            TransferTransportOverride.forceRelay &&
        target.preference != DirectTransferPreference.preferRelay &&
        _authService.currentUser?.uid != target.recipientUid &&
        lanSecret != null &&
        Zap.isRegistered<LocalNearbyService>())) {
      return null;
    }
    final nearby = Zap.find<LocalNearbyService>();
    final peer = nearby.findPeerForDevice(
      uid: target.recipientUid,
      deviceId: target.recipientDeviceId,
    );
    if (peer == null || peer.isExpired) return null;
    onStatus('Connecting on local network…');
    onEvent?.call('friend_lan_selected', data: {
      'sessionId': sessionResult.transferId,
      'targetUid': target.recipientUid,
      'targetDeviceId': target.recipientDeviceId,
    });
    return DirectTransferConnection(
      sessionId: sessionResult.transferId,
      sameLocalNetwork: true,
      allowPrivateHostCandidates: false,
      effectivePreference: WebRTCTransportPreference.preferDirect,
      connectionProfile: WebRTCConnectionProfile.lanOptimized,
      sessionResult: sessionResult,
      routeKind: TransferRouteKind.lan,
      connectionSubtype: TransferConnectionSubtype.nearbyCompat,
      fallbackUsed: false,
      fallbackChain: const [
        TransferConnectionSubtype.nearbyCompat,
        TransferConnectionSubtype.webrtcDirect,
        TransferConnectionSubtype.webrtcRelay,
      ],
      setupLatencyMs: sessionStopwatch.elapsedMilliseconds,
      lanPeer: peer,
      lanSecret: lanSecret,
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
