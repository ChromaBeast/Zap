import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

enum SmartTransferLane {
  local,
  remote,
}

class SmartTransferCoordinator extends AppResource {
  final SmartTransferAuthGateway _authService;
  final SmartTransferDeviceGateway _deviceService;
  final SmartTransferLocalGateway _localNearbyService;
  final SmartTransferRemoteGateway _remoteSendWorkflow;
  final LanDiscoveryService? _lanDiscoveryService;
  final LanDirectTransportService? _lanDirectTransportService;
  final NearbyNativeTransportService? _nearbyNativeTransportService;
  final GetStorage? _storage;
  TransferRouteQualityCache? _routeQualityCache;
  AutoTransferOrchestrator? _autoTransferOrchestrator;
  final AppSignalInt _routeDiagnosticsRevision = 0.signal;

  SmartTransferCoordinator({
    required SmartTransferAuthGateway authService,
    required SmartTransferDeviceGateway deviceService,
    required SmartTransferLocalGateway localNearbyService,
    required SmartTransferRemoteGateway remoteSendWorkflow,
    AutoTransferOrchestrator? autoTransferOrchestrator,
    LanDiscoveryService? lanDiscoveryService,
    LanDirectTransportService? lanDirectTransportService,
    NearbyNativeTransportService? nearbyNativeTransportService,
    GetStorage? storage,
  })  : _authService = authService,
        _deviceService = deviceService,
        _localNearbyService = localNearbyService,
        _remoteSendWorkflow = remoteSendWorkflow,
        _lanDiscoveryService = lanDiscoveryService ??
            (Zap.isRegistered<LanDiscoveryService>()
                ? Zap.find<LanDiscoveryService>()
                : null),
        _lanDirectTransportService = lanDirectTransportService ??
            (Zap.isRegistered<LanDirectTransportService>()
                ? Zap.find<LanDirectTransportService>()
                : null),
        _nearbyNativeTransportService = nearbyNativeTransportService ??
            (Zap.isRegistered<NearbyNativeTransportService>()
                ? Zap.find<NearbyNativeTransportService>()
                : null),
        _storage = storage,
        _autoTransferOrchestrator = autoTransferOrchestrator;

  int get routeDiagnosticsRevision => _routeDiagnosticsRevision.value;

  AutoTransferDecisionDiagnostics? get lastRouteDecision =>
      _autoTransferOrchestrator?.lastDecision;

  List<TransferRouteQualityEntry> get routeQualityEntries {
    return _autoRoute().routeQualityEntries();
  }

  @override
  void onInit() {
    super.onInit();
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
    // Ping cached trusted devices to warm connections and reduce first-click latency.
    unawaited(_warmTrustedDevices());
  }

  Future<void> _warmTrustedDevices() async {
    try {
      final ownerUid = _authService.currentUserId;
      if (ownerUid == null || _lanDiscoveryService == null) return;
      final devices = _deviceService.myDevices;
      for (final d in devices) {
        try {
          final cached = _lanDiscoveryService!.cachedEndpointForDevice(
              ownerUid, d.id,
              maxAge: const Duration(hours: 6));
          if (cached != null) {
            unawaited(_lanDiscoveryService!.pingEndpoint(cached));
          }
        } catch (_) {}
      }
    } catch (e) {
      Zap.log('SmartTransferCoordinator: warmTrustedDevices failed: $e');
    }
  }

  Future<SmartTransferLane> sendToDevice(
    DeviceModel device,
    List<ShareableFile> files,
  ) async {
    _ensureAuthenticated();
    unawaited(_lanDiscoveryService?.probeNow() ?? Future<void>.value());
    unawaited(_nearbyNativeTransportService?.start() ?? Future<void>.value());
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    // Prefer cached LAN endpoint when available to avoid discovery delay.
    try {
      final ownerUid = _authService.currentUserId;
      if (ownerUid != null &&
          _lanDiscoveryService != null &&
          _lanDirectTransportService != null) {
        final cached =
            _lanDiscoveryService!.cachedEndpointForDevice(ownerUid, device.id);
        if (cached != null) {
          final reachable = await _lanDiscoveryService!.pingEndpoint(cached);
          if (reachable) {
            final sent = await _lanDirectTransportService!
                .sendFilesToDevice(device, files, endpoint: cached);
            if (sent) return SmartTransferLane.local;
          }
        }
      }
    } catch (e) {
      Zap.log('SmartTransferCoordinator: cached LAN fast-path failed: $e');
    }

    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.device(
          device,
          ownerUid: _authService.currentUserId!,
        ),
        files: files,
      ),
    );
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToFriend(
    Friend friend,
    List<ShareableFile> files,
  ) async {
    unawaited(_lanDiscoveryService?.probeNow() ?? Future<void>.value());
    unawaited(_nearbyNativeTransportService?.start() ?? Future<void>.value());
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.friend(friend),
        files: files,
      ),
    );
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files,
  ) async {
    await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(peer),
        files: files,
      ),
    );
    return SmartTransferLane.local;
  }

  AutoTransferOrchestrator _autoRoute() {
    return _autoTransferOrchestrator ??= AutoTransferOrchestrator(
      transports: _buildTransports(),
      routeQualityCache: _routeQualityCache ??=
          TransferRouteQualityCache(storage: _storage),
      networkHintProvider: () => _deviceService.currentLocalNetworkPrefix,
      onDecisionRecorded: (_) {
        _routeDiagnosticsRevision.value += 1;
      },
    );
  }

  List<TransferTransport> _buildTransports() {
    final lanTransport = _lanDirectTransportService;
    final nativeTransport = _nearbyNativeTransportService;
    return [
      if (lanTransport != null)
        LanSocketTransferTransport(
          lanTransport: lanTransport,
          lanDiscoveryService: _lanDiscoveryService,
        ),
      if (nativeTransport != null)
        NearbyNativeTransferTransport(
          nearbyNativeTransport: nativeTransport,
        ),
      NearbyCompatTransferTransport(
        localNearbyService: _localNearbyService,
      ),
      RemoteSendTransferTransport(
        remoteGateway: _remoteSendWorkflow,
      ),
    ];
  }

  void _ensureAuthenticated() {
    if (_authService.currentUserId == null) {
      throw StateError('Sign in required to send files.');
    }
  }
}
