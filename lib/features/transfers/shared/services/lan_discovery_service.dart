import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:nsd/nsd.dart' as nsd;
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:get_storage/get_storage.dart';

class LanDiscoveredEndpoint {
  const LanDiscoveredEndpoint({
    required this.serviceName,
    required this.host,
    required this.port,
    required this.deviceId,
    required this.ownerUid,
    required this.version,
    required this.displayName,
    required this.discoveredAt,
  });

  final String serviceName;
  final String host;
  final int port;
  final String deviceId;
  final String ownerUid;
  final int version;
  final String displayName;
  final DateTime discoveredAt;

  String get cacheKey => '$ownerUid::$deviceId';

  Map<String, dynamic> toJson() {
    return {
      'serviceName': serviceName,
      'host': host,
      'port': port,
      'deviceId': deviceId,
      'ownerUid': ownerUid,
      'version': version,
      'displayName': displayName,
      'discoveredAt': discoveredAt.millisecondsSinceEpoch,
    };
  }

  factory LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic> json) {
    return LanDiscoveredEndpoint(
      serviceName: json['serviceName'] as String? ?? 'Zap LAN',
      host: json['host'] as String? ?? '',
      port: json['port'] as int? ?? 0,
      deviceId: json['deviceId'] as String? ?? '',
      ownerUid: json['ownerUid'] as String? ?? '',
      version: json['version'] as int? ?? 1,
      displayName: json['displayName'] as String? ?? 'Zap LAN',
      discoveredAt: DateTime.fromMillisecondsSinceEpoch(
          json['discoveredAt'] as int? ?? 0),
    );
  }
}

class LanDiscoveryService extends AppResource {
  LanDiscoveryService({
    AuthService? authService,
    DeviceService? deviceService,
  })  : _authService = authService ?? Zap.find<AuthService>(),
        _deviceService = deviceService ?? Zap.find<DeviceService>();

  static const serviceType = '_zap._tcp';
  static const Duration endpointCacheTtl = Duration(seconds: 30);
  static const Duration _probeDebounce = Duration(milliseconds: 200);

  final AuthService _authService;
  final DeviceService _deviceService;
  final GetStorage _storage = GetStorage();
  static const String _cacheKey = 'lan_discovery_cache_v1';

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
    try {
      await stopDiscovery();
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
        'ownerUid': Uint8List.fromList(utf8.encode(user.uid)),
        'version': Uint8List.fromList(utf8.encode(version.toString())),
        'display': Uint8List.fromList(utf8.encode(
          user.displayName?.trim().isNotEmpty == true
              ? user.displayName!.trim()
              : 'Zap Device',
        )),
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

  LanDiscoveredEndpoint? resolvedEndpointForDevice(
    String ownerUid,
    String deviceId,
  ) {
    final endpoint = resolvedEndpoints['$ownerUid::$deviceId'];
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
    final next = <String, LanDiscoveredEndpoint>{};
    for (final service in discovery.services) {
      final endpoint = _endpointFromService(service);
      if (endpoint == null) continue;
      next[endpoint.cacheKey] = endpoint;
      unawaited(_saveEndpointToCache(endpoint));
    }
    resolvedEndpoints.assignAll(next);
  }

  Future<void> _saveEndpointToCache(LanDiscoveredEndpoint endpoint) async {
    try {
      final raw = _storage.read(_cacheKey) as Map<dynamic, dynamic>?;
      final map =
          raw != null ? Map<String, dynamic>.from(raw) : <String, dynamic>{};
      map[endpoint.cacheKey] = endpoint.toJson();
      await _storage.write(_cacheKey, map);
    } catch (error) {
      Zap.log('LanDiscovery: cache save failed: $error');
    }
  }

  void _loadCachedEndpoints() {
    try {
      final raw = _storage.read(_cacheKey) as Map<dynamic, dynamic>?;
      if (raw == null || raw.isEmpty) return;
      final now = DateTime.now();
      final loaded = <String, LanDiscoveredEndpoint>{};
      raw.forEach((key, value) {
        try {
          final endpoint =
              LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic>.from(value));
          if (now.difference(endpoint.discoveredAt) <= endpointCacheTtl) {
            loaded[key as String] = endpoint;
          }
        } catch (_) {}
      });
      if (loaded.isNotEmpty) {
        resolvedEndpoints.assignAll(loaded);
      }
    } catch (error) {
      Zap.log('LanDiscovery: load cache failed: $error');
    }
  }

  LanDiscoveredEndpoint? cachedEndpointForDevice(
    String ownerUid,
    String deviceId, {
    Duration maxAge = endpointCacheTtl,
  }) {
    final live = resolvedEndpointForDevice(ownerUid, deviceId);
    if (live != null) return live;
    try {
      final raw = _storage.read(_cacheKey) as Map<dynamic, dynamic>?;
      if (raw == null) return null;
      final entry = raw['$ownerUid::$deviceId'];
      if (entry == null) return null;
      final endpoint =
          LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic>.from(entry));
      if (DateTime.now().difference(endpoint.discoveredAt) > maxAge) {
        raw.remove('$ownerUid::$deviceId');
        unawaited(_storage.write(_cacheKey, raw));
        return null;
      }
      return endpoint;
    } catch (error) {
      Zap.log('LanDiscovery: cachedEndpoint lookup failed: $error');
      return null;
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
    final ownerUid = _decodeTxtValue(txt, 'ownerUid');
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
    final bytes = txt?[key];
    if (bytes == null || bytes.isEmpty) return null;
    return utf8.decode(bytes).trim();
  }

  String _serviceNameFor(String deviceId) {
    final suffix = deviceId.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final shortSuffix = suffix.length <= 8 ? suffix : suffix.substring(0, 8);
    return 'Zap-$shortSuffix';
  }
}
