import 'dart:async';

import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

/// Friend LAN traffic uses the nearby HTTP/TCP transport with session-bound
/// encryption. It is available on Android and Windows before ICE is started.
class FriendLanTransferTransport extends TransferTransport {
  const FriendLanTransferTransport({
    required LocalNearbyService nearby,
    required TransferSessionService sessions,
    required SmartTransferDeviceGateway devices,
  })  : _nearby = nearby,
        _sessions = sessions,
        _devices = devices;

  final LocalNearbyService _nearby;
  final TransferSessionService _sessions;
  final SmartTransferDeviceGateway _devices;

  @override
  String get id => 'friend_lan_secure';

  @override
  Duration get probeTimeout => const Duration(milliseconds: 1800);

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    final uid = target.recipientUid;
    if (target.friend == null || uid == null) return _unavailable();
    final selected = target.nearbyPeer;
    final deviceId = target.recipientDeviceId;
    final peer = selected != null && _matches(target, selected)
        ? selected
        : deviceId != null
            ? await _nearby.waitForDevicePeer(
                uid: uid,
                deviceId: deviceId,
                timeout: const Duration(milliseconds: 1200),
              )
            : await _nearby.waitForUserPeer(
                uid,
                timeout: const Duration(milliseconds: 1200),
              );
    if (peer == null || !_matches(target, peer)) return _unavailable();
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
      score: 96,
      metadata: peer,
    );
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final peer = probeResult?.metadata as LocalNearbyPeer?;
    final uid = job.target.recipientUid;
    final senderDeviceId = _devices.currentDeviceId;
    if (peer == null ||
        uid == null ||
        senderDeviceId == null ||
        !_matches(job.target, peer)) {
      return _result(false);
    }
    final session = await _sessions.createSessionResult(
      recipientUid: uid,
      recipientDeviceId: peer.deviceId,
      senderDeviceId: senderDeviceId,
    );
    final secret = session.sessionRecord?.lanSecret;
    if (secret == null) {
      unawaited(_sessions.cancelSession(session.transferId));
      return _result(false);
    }
    final outcome = await _nearby.sendFilesToPeerWithResult(
      peer,
      job.files,
      friendSessionId: session.transferId,
      friendSecret: secret,
      silentFailure: true,
      handshakeTimeout: const Duration(seconds: 7),
    );
    if (!outcome.started && !outcome.terminalFailure) {
      // Nothing reached the recipient, so the session is unused; drop it
      // instead of leaving its LAN secret valid for the full TTL.
      unawaited(_sessions.cancelSession(session.transferId));
    }
    if (outcome.terminalFailure) {
      return TransferExecutionResult(
        transportId: id,
        started: false,
        routeKind: SmartTransferRouteKind.lan,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        localLane: true,
        terminalFailure: true,
        detail: outcome.detail ?? AppCopy.text('ui9dd9ee2a'),
      );
    }
    return _result(outcome.started);
  }

  bool _matches(AutoTransferTarget target, LocalNearbyPeer peer) =>
      !peer.isExpired &&
      peer.publicKey != 'nearby-native' &&
      peer.uid == target.recipientUid &&
      (target.recipientDeviceId == null ||
          peer.deviceId == target.recipientDeviceId);

  TransportProbeResult _unavailable() => TransportProbeResult.unavailable(
        transportId: id,
        routeKind: SmartTransferRouteKind.lan,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
      );

  TransferExecutionResult _result(bool started) => TransferExecutionResult(
        transportId: id,
        started: started,
        routeKind: SmartTransferRouteKind.lan,
        connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
        localLane: true,
      );

  @override
  Future<void> cancel(String transferId) => _nearby.cancelTransfer(transferId);
}
