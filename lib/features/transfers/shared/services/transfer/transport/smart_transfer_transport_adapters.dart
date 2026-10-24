import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';

export 'smart_transfer_transport_remote.dart';

class LanSocketTransferTransport extends TransferTransport {
  const LanSocketTransferTransport({
    required LanDirectTransportService lanTransport,
    required LanDiscoveryService? lanDiscoveryService,
    Future<void> Function()? refreshNetworkContext,
  })  : _lanTransport = lanTransport,
        _lanDiscoveryService = lanDiscoveryService,
        _refreshNetworkContext = refreshNetworkContext;

  final LanDirectTransportService _lanTransport;
  final LanDiscoveryService? _lanDiscoveryService;
  final Future<void> Function()? _refreshNetworkContext;

  @override
  String get id => SmartTransferConnectionSubtype.lanSocket;

  @override
  bool get supportsPreparation => true;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    final device = target.device;
    final ownerUid = target.recipientUid;
    final discovery = _lanDiscoveryService;
    if (device == null || ownerUid == null) {
      return _unavailable(TransportFailureReason.unsupported);
    }
    var canAttempt = _lanTransport.canAttemptDevice(
      device,
      sameAccount: true,
    );
    final refreshNetworkContext = _refreshNetworkContext;
    if (!canAttempt && refreshNetworkContext != null) {
      await refreshNetworkContext();
      canAttempt = _lanTransport.canAttemptDevice(device, sameAccount: true);
    }
    if (!canAttempt) {
      return _unavailable();
    }
    final endpoint = discovery?.cachedEndpointForDevice(ownerUid, device.id);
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
    try {
      final sent = await _lanTransport.sendFilesToDevice(
        device,
        job.files,
        endpoint: probeResult?.metadata as LanDiscoveredEndpoint?,
        silentFailure: true,
        connectTimeout: const Duration(milliseconds: 900),
      );
      return _result(started: sent);
    } on LanDirectTransferStartedException catch (error) {
      return _terminalLanFailure(error);
    }
  }

  @override
  Future<PreparedTransferRoute?> prepare(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final device = job.target.device;
    if (device == null) return null;
    final connection = await _lanTransport.prepareDeviceConnection(
      device,
      endpoint: probeResult?.metadata as LanDiscoveredEndpoint?,
      connectTimeout: const Duration(milliseconds: 900),
    );
    if (connection == null) return null;
    return _PreparedLanSocketRoute(
      transport: _lanTransport,
      connection: connection,
      device: device,
      job: job,
    );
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

class _PreparedLanSocketRoute extends PreparedTransferRoute {
  _PreparedLanSocketRoute({
    required this.transport,
    required this.connection,
    required this.device,
    required this.job,
  });

  final LanDirectTransportService transport;
  final PreparedLanConnection connection;
  final DeviceModel device;
  final AutoTransferJob job;

  @override
  String get transportId => SmartTransferConnectionSubtype.lanSocket;

  @override
  Future<TransferExecutionResult> commit() async {
    try {
      final sent = await transport.sendFilesToDevice(
        device,
        job.files,
        preparedConnection: connection,
        silentFailure: true,
      );
      return TransferExecutionResult(
        transportId: transportId,
        started: sent,
        routeKind: SmartTransferRouteKind.lan,
        connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
        localLane: true,
      );
    } on LanDirectTransferStartedException catch (error) {
      return _terminalLanFailure(error);
    }
  }

  @override
  Future<void> dispose() => connection.dispose();
}

TransferExecutionResult _terminalLanFailure(Object error) =>
    TransferExecutionResult(
      transportId: SmartTransferConnectionSubtype.lanSocket,
      started: false,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: SmartTransferConnectionSubtype.lanSocket,
      localLane: true,
      terminalFailure: true,
      detail: error.toString(),
    );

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
    if (peer == null || peer.isExpired) return _unavailable();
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
        probeResult?.metadata as LocalNearbyPeer? ??
        await _resolvePeer(job.target);
    if (peer == null || peer.isExpired) return _result(started: false);
    try {
      final sent = await _nearbyNativeTransport.sendFilesToPeer(
        peer,
        job.files,
        silentFailure: true,
      );
      return _result(started: sent);
    } on NearbySendFailure catch (error) {
      return _result(
        started: false,
        terminalFailure: error.result.terminalFailure,
        detail: error.result.detail,
      );
    } catch (error) {
      return _result(
        started: false,
        terminalFailure: true,
        detail: error.toString(),
      );
    }
  }

  Future<LocalNearbyPeer?> _resolvePeer(AutoTransferTarget target) {
    if (!_nearbyNativeTransport.isAvailable) {
      return Future<LocalNearbyPeer?>.value();
    }
    final peer = target.nearbyPeer;
    if (peer != null && !peer.isExpired && peer.publicKey == 'nearby-native') {
      return Future<LocalNearbyPeer?>.value(peer);
    }
    final uid = target.recipientUid;
    final deviceId = target.recipientDeviceId;
    if (uid != null && deviceId != null) {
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

  TransferExecutionResult _result({
    required bool started,
    bool terminalFailure = false,
    String? detail,
  }) {
    return TransferExecutionResult(
      transportId: id,
      started: started,
      terminalFailure: terminalFailure,
      detail: detail,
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
