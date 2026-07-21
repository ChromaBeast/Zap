import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

export 'smart_transfer_transport_remote.dart';

class LanSocketTransferTransport extends TransferTransport {
  const LanSocketTransferTransport({
    required LanDirectTransportService lanTransport,
    required LanDiscoveryService? lanDiscoveryService,
  })  : _lanTransport = lanTransport,
        _lanDiscoveryService = lanDiscoveryService;

  final LanDirectTransportService _lanTransport;
  final LanDiscoveryService? _lanDiscoveryService;

  @override
  String get id => SmartTransferConnectionSubtype.lanSocket;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    final device = target.device;
    final ownerUid = target.recipientUid;
    final discovery = _lanDiscoveryService;
    if (device == null || ownerUid == null || discovery == null) {
      return _unavailable(TransportFailureReason.unsupported);
    }
    final endpoint = discovery.resolvedEndpointForDevice(ownerUid, device.id);
    final canAttempt = _lanTransport.canAttemptDevice(
      device,
      sameAccount: true,
    );
    if (!canAttempt || endpoint == null) {
      return _unavailable();
    }
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
      score: 100,
      metadata: endpoint,
    );
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final device = job.target.device;
    if (device == null) {
      throw StateError('LAN socket transfer requires a device target.');
    }
    final sent = await _lanTransport.sendFilesToDevice(
      device,
      job.files,
      endpoint: probeResult?.metadata as LanDiscoveredEndpoint?,
      silentFailure: true,
    );
    return _result(started: sent);
  }

  TransportProbeResult _unavailable([
    TransportFailureReason reason = TransportFailureReason.unavailable,
  ]) {
    return TransportProbeResult.unavailable(
      transportId: id,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
      failureReason: reason,
    );
  }

  TransferExecutionResult _result({required bool started}) {
    return TransferExecutionResult(
      transportId: id,
      started: started,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
      localLane: true,
    );
  }

  @override
  Future<void> cancel(String transferId) async {
    await _lanTransport.cancelTransfer(transferId);
  }
}

class NearbyNativeTransferTransport extends TransferTransport {
  const NearbyNativeTransferTransport({
    required NearbyNativeTransportService nearbyNativeTransport,
  }) : _nearbyNativeTransport = nearbyNativeTransport;

  final NearbyNativeTransportService _nearbyNativeTransport;

  @override
  String get id => SmartTransferConnectionSubtype.nearbyNative;

  @override
  Duration get probeTimeout => const Duration(milliseconds: 2600);

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    final peer = await _resolvePeer(target);
    if (peer == null) return _unavailable();
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
      score: 82,
      metadata: peer,
    );
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final peer =
        probeResult?.metadata as LocalNearbyPeer? ?? await _resolvePeer(job.target);
    if (peer == null) return _result(started: false);
    final sent = await _nearbyNativeTransport.sendFilesToPeer(
      peer,
      job.files,
      silentFailure: true,
    );
    return _result(started: sent);
  }

  Future<LocalNearbyPeer?> _resolvePeer(AutoTransferTarget target) {
    if (!_nearbyNativeTransport.isAvailable) {
      return Future<LocalNearbyPeer?>.value();
    }
    final peer = target.nearbyPeer;
    if (peer != null && peer.publicKey == 'nearby-native') {
      return Future<LocalNearbyPeer?>.value(peer);
    }
    final uid = target.recipientUid;
    final deviceId = target.recipientDeviceId;
    if (target.device != null && uid != null && deviceId != null) {
      return _nearbyNativeTransport.waitForDevicePeer(
        uid: uid,
        deviceId: deviceId,
      );
    }
    if (target.friend != null && uid != null) {
      return _nearbyNativeTransport.waitForUserPeer(uid);
    }
    return Future<LocalNearbyPeer?>.value();
  }

  TransportProbeResult _unavailable() {
    return TransportProbeResult.unavailable(
      transportId: id,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
    );
  }

  TransferExecutionResult _result({required bool started}) {
    return TransferExecutionResult(
      transportId: id,
      started: started,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyNative,
      localLane: true,
    );
  }

  @override
  Future<void> cancel(String transferId) async {
    await _nearbyNativeTransport.cancelTransfer(transferId);
  }
}
