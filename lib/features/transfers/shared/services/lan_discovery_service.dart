import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show VoidCallback, visibleForTesting;
import 'package:zap/shared/state/zap.dart';
import 'package:nsd/nsd.dart' as nsd;
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_secure_channel.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:get_storage/get_storage.dart';

part 'lan_discovery_endpoint.dart';
part 'lan_discovery_cache.dart';

class LanDiscoveryService extends AppResource {
  LanDiscoveryService({
    AuthService? authService,
    DeviceService? deviceService,
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>();

  static const serviceType = '_zap._tcp';
  static const Duration endpointCacheTtl = Duration(seconds: 30);

  /// Other people's devices kept in memory. Anyone on the network can
  /// advertise any number of services.
  static const int _maxForeignEndpoints = 200;

  /// This account's own devices kept in memory and in the stored cache. The
  /// owner tag is public, so a stranger can advertise under it too.
  @visibleForTesting
  static const int maxOwnEndpoints = 50;
  // Debounce must be long enough that a re-probe can't be triggered before
  // the previous NSD start has had time to surface peers (~500-1500 ms).
  static const Duration _probeDebounce = Duration(seconds: 5);

  final AuthService _authService;
  final DeviceService _deviceService;
  final GetStorage _storage = GetStorage();
  static const String _cacheKey = 'lan_discovery_cache_v2';

  final AppSignalMap<String, LanDiscoveredEndpoint> resolvedEndpoints =
      <String, LanDiscoveredEndpoint>{}.signal;

  StreamSubscription? _authSub;
  nsd.Discovery? _discovery;
  VoidCallback? _discoveryListener;
  nsd.Registration? _registration;
  int? _advertisedPort;
  Future<void>? _probeFuture;
  DateTime? _lastProbeAt;

  bool get isSupportedPlatform =>
      !AppPlatform.isWeb &&
      (Platform.isAndroid ||
          Platform.isIOS ||
          Platform.isMacOS ||
          Platform.isWindows);

  @override
  void onInit() {
    super.onInit();
    _loadCachedEndpoints();
    _authSub = _authService.userChanges.listen((user) async {
      if (user == null) {
        await stopAdvertising();
        await stopDiscovery();
        resolvedEndpoints.clear();
        return;
      }
      await startDiscovery();
    });
    if (_authService.currentUser != null) {
      unawaited(startDiscovery());
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    unawaited(stopAdvertising());
    unawaited(stopDiscovery());
    super.onClose();
  }

  Future<void> startDiscovery() async {
    if (!isSupportedPlatform || _discovery != null) return;
    try {
      final discovery = await nsd.startDiscovery(
        serviceType,
        ipLookupType: nsd.IpLookupType.any,
      );
      _discovery = discovery;
      void handleUpdate() => _refreshResolvedEndpoints();

      _discoveryListener = handleUpdate;
      discovery.addListener(handleUpdate);
      _refreshResolvedEndpoints();
    } catch (error) {
      Zap.log('LanDiscovery: startDiscovery failed: $error');
    }
  }

  /// Forces a fresh NSD discovery pass so the platform sends probes
  /// immediately when the transfer workflow becomes active.
  Future<void> probeNow() {
    final existing = _probeFuture;
    if (existing != null) return existing;

    final lastProbeAt = _lastProbeAt;
    if (lastProbeAt != null &&
        DateTime.now().difference(lastProbeAt) < _probeDebounce) {
      return Future<void>.value();
    }

    final future = _probeNow();
    _probeFuture = future.whenComplete(() {
      _probeFuture = null;
      _lastProbeAt = DateTime.now();
    });
    return _probeFuture!;
  }

  Future<void> _probeNow() async {
    if (!isSupportedPlatform || _authService.currentUser == null) return;
    // If discovery is already running, refresh resolved endpoints in-place.
    // Stopping and restarting NSD flushes all resolved peer state, which means
    // resolvedEndpointForDevice() returns null immediately after a restart and
    // defeats the LAN fast-path for the first send after each probe.
    if (_discovery != null) {
      _refreshResolvedEndpoints();
      return;
    }
    try {
      await startDiscovery();
    } catch (error) {
      Zap.log('LanDiscovery: probeNow failed: $error');
    }
  }

  Future<void> stopDiscovery() async {
    final discovery = _discovery;
    if (discovery == null) return;
    final listener = _discoveryListener;
    if (listener != null) {
      discovery.removeListener(listener);
    }
    _discoveryListener = null;
    _discovery = null;
    try {
      await nsd.stopDiscovery(discovery);
    } catch (_) {}
  }

  Future<void> syncAdvertising({
    required int port,
    required int version,
  }) async {
    if (!isSupportedPlatform) return;
    final user = _authService.currentUser;
    final deviceId = _deviceService.currentDeviceId;
    if (user == null || deviceId == null || deviceId.isEmpty) return;
    if (_advertisedPort == port && _registration != null) return;

    final service = nsd.Service(
      name: _serviceNameFor(deviceId),
      type: serviceType,
      port: port,
      txt: <String, Uint8List>{
        'deviceId': Uint8List.fromList(utf8.encode(deviceId)),
        // A one-way tag, so the account id itself is not broadcast.
        'ownerTag':
            Uint8List.fromList(utf8.encode(LanDirectAuth.ownerTag(user.uid))),
        // No name: every device on the network can read these records, and
        // matching needs only the tags above.
        'version': Uint8List.fromList(utf8.encode(version.toString())),
      },
    );

    await stopAdvertising();
    try {
      _registration = await nsd.register(service);
      _advertisedPort = port;
    } catch (error) {
      _advertisedPort = null;
      Zap.log('LanDiscovery: register failed: $error');
    }
  }

  Future<void> stopAdvertising() async {
    final registration = _registration;
    _registration = null;
    _advertisedPort = null;
    if (registration == null) return;
    try {
      await nsd.unregister(registration);
    } catch (_) {}
  }

  /// Endpoints are keyed by the owner's published tag and the device id.
  static String _endpointKey(String ownerUid, String deviceId) =>
      '${LanDirectAuth.ownerTag(ownerUid)}::$deviceId';

  LanDiscoveredEndpoint? resolvedEndpointForDevice(
    String ownerUid,
    String deviceId,
  ) {
    final endpoint = resolvedEndpoints[_endpointKey(ownerUid, deviceId)];
    if (endpoint == null) return null;
    if (DateTime.now().difference(endpoint.discoveredAt) > endpointCacheTtl) {
      resolvedEndpoints.remove(endpoint.cacheKey);
      return null;
    }
    return endpoint;
  }

  void _refreshResolvedEndpoints() {
    final discovery = _discovery;
    if (discovery == null) return;
    final uid = _authService.currentUser?.uid;
    final ownTag = uid == null ? null : LanDirectAuth.ownerTag(uid);
    final ownDeviceIds = {
      for (final device in _deviceService.myDevices) device.id,
    };
    final own = <String, LanDiscoveredEndpoint>{};
    final foreign = <String, LanDiscoveredEndpoint>{};
    for (final service in discovery.services) {
      final endpoint = _endpointFromService(service);
      if (endpoint == null) continue;
      if (endpoint.ownerUid == ownTag) {
        // Known devices always fit, however many strangers use the tag.
        if (own.length < maxOwnEndpoints ||
            ownDeviceIds.contains(endpoint.deviceId)) {
          own[endpoint.cacheKey] = endpoint;
        }
      } else if (foreign.length < _maxForeignEndpoints) {
        foreign[endpoint.cacheKey] = endpoint;
      }
    }
    resolvedEndpoints.assignAll({...foreign, ...own});
    // Only this account's devices are ever looked up in the stored cache.
    if (own.isNotEmpty) {
      unawaited(_saveEndpointsToCache(own));
    }
  }

  Future<bool> pingEndpoint(LanDiscoveredEndpoint endpoint,
      {Duration timeout = const Duration(seconds: 2)}) async {
    try {
      final socket =
          await Socket.connect(endpoint.host, endpoint.port, timeout: timeout);
      socket.destroy();
      return true;
    } catch (_) {
      return false;
    }
  }

  LanDiscoveredEndpoint? _endpointFromService(nsd.Service service) {
    final txt = service.txt;
    final deviceId = _decodeTxtValue(txt, 'deviceId');
    // Holds the owner's tag, not their uid: see [_endpointKey].
    final ownerUid = _decodeTxtValue(txt, 'ownerTag');
    if (deviceId == null || ownerUid == null) return null;

    final host = _resolveHost(service);
    final port = service.port;
    if (host == null || host.isEmpty || port == null || port <= 0) {
      return null;
    }

    final versionValue = _decodeTxtValue(txt, 'version');
    return LanDiscoveredEndpoint(
      serviceName: service.name ?? 'Zap LAN',
      host: host,
      port: port,
      deviceId: deviceId,
      ownerUid: ownerUid,
      version: int.tryParse(versionValue ?? '') ?? 1,
      displayName: _decodeTxtValue(txt, 'display') ?? service.name ?? 'Zap LAN',
      discoveredAt: DateTime.now(),
    );
  }

  String? _resolveHost(nsd.Service service) {
    final host = service.host;
    if (host != null && host.trim().isNotEmpty) {
      return host.trim();
    }
    final addresses = service.addresses;
    if (addresses != null && addresses.isNotEmpty) {
      return addresses.first.address;
    }
    return null;
  }

  String? _decodeTxtValue(Map<String, Uint8List?>? txt, String key) {
    return decodeLanTxtValue(txt?[key]);
  }

  String _serviceNameFor(String deviceId) {
    final suffix = deviceId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final shortSuffix = suffix.length <= 8 ? suffix : suffix.substring(0, 8);
    return 'Zap-$shortSuffix';
  }
}

/// The text of one TXT value, or null when it is empty or not valid UTF-8:
/// the bytes come from the network, and one bad record must not stop the rest.
@visibleForTesting
String? decodeLanTxtValue(Uint8List? bytes) {
  if (bytes == null || bytes.isEmpty) return null;
  try {
    return utf8.decode(bytes).trim();
  } on FormatException {
    return null;
  }
}
