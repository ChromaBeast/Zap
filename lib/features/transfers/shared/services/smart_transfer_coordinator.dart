import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/friend_lan_transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/session/transfer_session_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_kill_switch.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/core/widgets/app_toast.dart';

part 'smart_transfer_coordinator_extension.dart';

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

  /// Whether the user routes every send through the privacy relay.
  bool get _privacyRelayOn =>
      _storage != null && ConnectionPreferences(_storage).privacyRelay;
  final List<Friend> Function() _friendsProvider;
  TransferRouteQualityCache? _routeQualityCache;
  AutoTransferOrchestrator? _autoTransferOrchestrator;
  DateTime? _lastNetworkRefresh;
  Future<void>? _networkRefresh;
  DateTime? _lastDiscoveryStart;
  DateTime? _lastFallbackToastAt;
  final AppSignalInt _routeDiagnosticsRevision = 0.signal;

  /// Surfaces a LAN->internet fallback so users understand why a transfer is
  /// on the slower path. Throttled: at most one toast per 10 seconds.
  void _maybeNotifyRouteFallback(AutoTransferDecisionDiagnostics? diagnostics) {
    if (diagnostics == null) return;
    final selected = diagnostics.selectedTransportId;
    if (selected == null || !selected.contains('webrtc')) return;
    final directWasAvailable = diagnostics.candidates.any(
      (candidate) =>
          candidate.available && !candidate.transportId.contains('webrtc'),
    );
    if (!directWasAvailable) return;
    final now = DateTime.now();
    final last = _lastFallbackToastAt;
    if (last != null && now.difference(last) < const Duration(seconds: 10)) {
      return;
    }
    // Headless environments (unit tests, background isolates) have no UI.
    final context = Zap.context;
    if (context == null || !context.mounted) return;
    _lastFallbackToastAt = now;
    try {
      AppToast.info(AppCopy.text('uic5e1f8b'));
    } catch (_) {}
  }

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
    List<Friend> Function()? friendsProvider,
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
        _friendsProvider = friendsProvider ??
            (() => Zap.isRegistered<FriendsService>()
                ? Zap.find<FriendsService>().friends.toList()
                : []),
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
    if (!CapabilityDetector.hasNearbyDiscoverySupport()) return;
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
    // Ping cached trusted devices to warm connections and reduce first-click latency.
    unawaited(_warmTrustedDevices());
  }

  Future<SmartTransferLane> sendToDevice(
    DeviceModel device,
    List<ShareableFile> files, {
    TransferSendMode mode = TransferSendMode.auto,
  }) async {
    _ensureAuthenticated();
    if (mode != TransferSendMode.local && _privacyRelayOn) {
      await _remoteSendWorkflow.sendFilesToDeviceBatch(files, device);
      return SmartTransferLane.remote;
    }
    if (mode != TransferSendMode.remote) {
      startDiscoveryIfNeeded();
      _maybeRefreshNetworkContext();
    }
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.device(
          device,
          ownerUid: _authService.currentUserId!,
        ),
        files: files,
        mode: mode,
      ),
    );
    if (result.execution.terminalFailure) {
      throw StateError(
          result.execution.detail ?? 'Transfer failed after starting.');
    }
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  String? _lastOrchestratorNetworkPrefix;

  AutoTransferOrchestrator _autoRoute() {
    final currentPrefix = _deviceService.currentLocalNetworkPrefix;
    final prefixChanged = currentPrefix != _lastOrchestratorNetworkPrefix;
    if (_autoTransferOrchestrator == null || prefixChanged) {
      _autoTransferOrchestrator = AutoTransferOrchestrator(
        transports: _buildTransports(),
        routeQualityCache: _routeQualityCache ??=
            TransferRouteQualityCache(storage: _storage),
        networkHintProvider: () => _deviceService.currentLocalNetworkPrefix,
        disabledRoutesProvider: activeDisabledTransferRoutes,
        onDecisionRecorded: (diagnostics) {
          _routeDiagnosticsRevision.value += 1;
          _maybeNotifyRouteFallback(diagnostics);
        },
      );
      _lastOrchestratorNetworkPrefix = currentPrefix;
    }
    return _autoTransferOrchestrator!;
  }

  void _ensureAuthenticated() {
    if (_authService.currentUserId == null) {
      throw StateError('Sign in required to send files.');
    }
  }

  /// Refreshes the network context at most once every 30 seconds to avoid
  /// redundant DNS/network probes when the user sends multiple files rapidly.
  Future<void> _maybeRefreshNetworkContext() {
    final pending = _networkRefresh;
    if (pending != null) return pending;
    final now = DateTime.now();
    final last = _lastNetworkRefresh;
    if (last == null || now.difference(last) > const Duration(seconds: 30)) {
      _lastNetworkRefresh = now;
      return _networkRefresh = _deviceService
          .refreshNetworkContext(syncToDatabase: false)
          .catchError((Object error) {
        _lastNetworkRefresh = null;
        Zap.log('SmartTransferCoordinator: network refresh failed: $error');
      }).whenComplete(() => _networkRefresh = null);
    }
    return Future<void>.value();
  }

  void startDiscoveryIfNeeded() {
    if (!CapabilityDetector.hasNearbyDiscoverySupport()) return;
    final now = DateTime.now();
    final lastStart = _lastDiscoveryStart;
    if (lastStart == null ||
        now.difference(lastStart) > const Duration(seconds: 5)) {
      _lastDiscoveryStart = now;
      unawaited(_lanDiscoveryService?.probeNow() ?? Future<void>.value());
      unawaited(_nearbyNativeTransportService?.start() ?? Future<void>.value());
      _localNearbyService.startWatchingNearby();
      unawaited(_localNearbyService.startOwnDevicePresence());
    }
  }
}
