import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/direct_transfer_models.dart';
import 'package:zap/shared/models/device_model.dart';

class NearbyCompatTransferTransport extends TransferTransport {
  const NearbyCompatTransferTransport({
    required SmartTransferLocalGateway localNearbyService,
  }) : _localNearbyService = localNearbyService;

  final SmartTransferLocalGateway _localNearbyService;

  @override
  String get id => SmartTransferConnectionSubtype.nearbyCompat;

  @override
  Duration get probeTimeout => const Duration(milliseconds: 2600);

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    final peer = await _resolvePeer(target);
    if (peer == null) return _unavailable();
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
      score: 72,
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
    final sent = await _localNearbyService.sendFilesToPeer(
      peer,
      job.files,
      silentFailure: true,
    );
    return _result(started: sent);
  }

  Future<LocalNearbyPeer?> _resolvePeer(AutoTransferTarget target) {
    final peer = target.nearbyPeer;
    if (peer != null) {
      return Future<LocalNearbyPeer?>.value(peer);
    }
    final uid = target.recipientUid;
    final deviceId = target.recipientDeviceId;
    if (target.device != null && uid != null && deviceId != null) {
      return _localNearbyService.waitForDevicePeer(
        uid: uid,
        deviceId: deviceId,
      );
    }
    if (target.friend != null && uid != null) {
      return _localNearbyService.waitForUserPeer(uid);
    }
    return Future<LocalNearbyPeer?>.value();
  }

  TransportProbeResult _unavailable() {
    return TransportProbeResult.unavailable(
      transportId: id,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
    );
  }

  TransferExecutionResult _result({required bool started}) {
    return TransferExecutionResult(
      transportId: id,
      started: started,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: SmartTransferConnectionSubtype.nearbyCompat,
      localLane: true,
    );
  }

  @override
  Future<void> cancel(String transferId) async {
    await _localNearbyService.cancelTransfer(transferId);
  }
}

class RemoteSendTransferTransport extends TransferTransport {
  const RemoteSendTransferTransport({
    required SmartTransferRemoteGateway remoteGateway,
  }) : _remoteGateway = remoteGateway;

  final SmartTransferRemoteGateway _remoteGateway;

  @override
  String get id => SmartTransferConnectionSubtype.webrtcDirect;

  @override
  bool get supportsPreparation =>
      _remoteGateway is SmartTransferPreparedRemoteGateway &&
      (_remoteGateway as SmartTransferPreparedRemoteGateway)
          .supportsPreparedDeviceConnection;

  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final device = job.target.device;
    final gateway = _remoteGateway;
    if (device == null || gateway is! SmartTransferPreparedRemoteGateway) {
      return null;
    }
    final preparedGateway = gateway as SmartTransferPreparedRemoteGateway;
    if (!preparedGateway.supportsPreparedDeviceConnection) return null;
    final connection = await preparedGateway.prepareDeviceConnection(device);
    if (connection == null) return null;
    return _PreparedRemoteDeviceRoute(preparedGateway, connection, device, job);
  }

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    if (target.device == null && target.friend == null) {
      return TransportProbeResult.unavailable(
        transportId: id,
        routeKind: SmartTransferRouteKind.remote,
        connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
        failureReason: TransportFailureReason.unsupported,
      );
    }
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      score: 25,
    );
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    final device = job.target.device;
    final friend = job.target.friend;
    if (device != null) {
      await _remoteGateway.sendFilesToDeviceBatch(job.files, device);
    } else if (friend != null) {
      await _remoteGateway.sendFilesToFriendBatch(job.files, friend);
    } else {
      throw StateError('Remote transfer requires a device or friend target.');
    }
    return const TransferExecutionResult(
      transportId: SmartTransferConnectionSubtype.webrtcDirect,
      started: true,
      routeKind: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      localLane: false,
    );
  }

  @override
  Future<void> cancel(String transferId) async {
    await _remoteGateway.cancelTransfer(transferId);
  }
}

class _PreparedRemoteDeviceRoute extends PreparedTransferRoute {
  _PreparedRemoteDeviceRoute(this.gateway, this.connection, this.device, this.job);

  final SmartTransferPreparedRemoteGateway gateway;
  final DirectTransferConnection connection;
  final DeviceModel device;
  final AutoTransferJob job;

  @override
  String get transportId => SmartTransferConnectionSubtype.webrtcDirect;

  @override
  Future<TransferExecutionResult> commit() async {
    await gateway.sendPreparedFilesToDeviceBatch(job.files, device, connection);
    return const TransferExecutionResult(
      transportId: SmartTransferConnectionSubtype.webrtcDirect,
      started: true,
      routeKind: SmartTransferRouteKind.remote,
      connectionSubtype: SmartTransferConnectionSubtype.webrtcDirect,
      localLane: false,
    );
  }

  @override
  Future<void> dispose() => gateway.disposePreparedConnection(connection);
}
