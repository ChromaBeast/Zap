part of 'device_service.dart';

class _DeviceNetworkContext {
  final String? ipAddress;
  final String? localNetworkPrefix;

  const _DeviceNetworkContext({
    required this.ipAddress,
    required this.localNetworkPrefix,
  });
}

class _NetworkContextRefreshState {
  Future<void>? inFlight;
  bool syncToDatabaseRequested = false;
}

final Expando<_NetworkContextRefreshState> _networkContextRefreshState =
    Expando<_NetworkContextRefreshState>();

extension DeviceServiceNetworkContext on DeviceService {
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {
    final state =
        _networkContextRefreshState[this] ??= _NetworkContextRefreshState();
    final inFlight = state.inFlight;
    if (inFlight != null) {
      if (syncToDatabase) {
        state.syncToDatabaseRequested = true;
      }
      return inFlight;
    }

    state.syncToDatabaseRequested = syncToDatabase;
    final future = _refreshNetworkContext(state);
    state.inFlight = future.whenComplete(() {
      state.inFlight = null;
      state.syncToDatabaseRequested = false;
    });
    return state.inFlight!;
  }

  Future<void> _refreshNetworkContext(_NetworkContextRefreshState state) async {
    final context = await _captureNetworkContext();
    final previousIpAddress = _currentIpAddress;
    final previousPrefix = _currentLocalNetworkPrefix;
    _currentIpAddress = context.ipAddress;
    final nextPrefix = context.localNetworkPrefix;
    final hasChanged =
        context.ipAddress != previousIpAddress || nextPrefix != previousPrefix;
    _currentLocalNetworkPrefix = nextPrefix;
    if (!state.syncToDatabaseRequested || !hasChanged) {
      return;
    }

    final uid = _auth.currentUser?.uid;
    final deviceId = _currentDeviceId;
    if (uid == null || deviceId == null || deviceId.isEmpty) {
      return;
    }

    await _db.ref('users/$uid/devices/$deviceId/private').update({
      'ipAddress': context.ipAddress,
      'localNetworkPrefix': context.localNetworkPrefix,
    });
  }

  Future<_DeviceNetworkContext> _captureNetworkContext() async {
    if (kIsWeb) {
      return const _DeviceNetworkContext(
        ipAddress: null,
        localNetworkPrefix: null,
      );
    }

    try {
      final info = NetworkInfo();
      var ipAddress = await info.getWifiIP();
      if (ipAddress == null || ipAddress.isEmpty) {
        ipAddress = await _lookupLocalIpAddress();
      }
      return _DeviceNetworkContext(
        ipAddress: ipAddress,
        localNetworkPrefix: _deriveLocalNetworkPrefix(ipAddress),
      );
    } catch (error) {
      Zap.log('DeviceService: refreshNetworkContext failed: $error');
      return const _DeviceNetworkContext(
        ipAddress: null,
        localNetworkPrefix: null,
      );
    }
  }

  Future<String?> _lookupLocalIpAddress() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );

      final sorted = List<NetworkInterface>.from(interfaces)
        ..sort((a, b) {
          final aName = a.name.toLowerCase();
          final bName = b.name.toLowerCase();
          final aIsVirt = aName.contains('virtual') ||
              aName.contains('vethernet') ||
              aName.contains('wsl') ||
              aName.contains('docker') ||
              aName.contains('vmnet');
          final bIsVirt = bName.contains('virtual') ||
              bName.contains('vethernet') ||
              bName.contains('wsl') ||
              bName.contains('docker') ||
              bName.contains('vmnet');
          if (aIsVirt != bIsVirt) return aIsVirt ? 1 : -1;
          final aIsPrimary = aName.contains('wi-fi') ||
              aName.contains('wifi') ||
              aName.contains('wlan') ||
              aName.contains('ethernet') ||
              aName.contains('eth') ||
              aName.contains('en');
          final bIsPrimary = bName.contains('wi-fi') ||
              bName.contains('wifi') ||
              bName.contains('wlan') ||
              bName.contains('ethernet') ||
              bName.contains('eth') ||
              bName.contains('en');
          if (aIsPrimary != bIsPrimary) return aIsPrimary ? -1 : 1;
          return 0;
        });

      for (final interface in sorted) {
        for (final addr in interface.addresses) {
          final ip = addr.address;
          if (_isPrivateIpv4(ip)) return ip;
        }
      }

      for (final interface in sorted) {
        for (final addr in interface.addresses) {
          final ip = addr.address;
          if (!addr.isLoopback && !addr.isLinkLocal && ip.isNotEmpty) {
            return ip;
          }
        }
      }
    } catch (e) {
      Zap.log('DeviceService: interface lookup failed: $e');
    }
    return null;
  }

  bool _isPrivateIpv4(String ip) {
    final parts = ip.split('.');
    if (parts.length != 4) return false;
    final first = int.tryParse(parts[0]);
    final second = int.tryParse(parts[1]);
    if (first == null || second == null) return false;
    if (first == 10) return true;
    if (first == 192 && second == 168) return true;
    if (first == 172 && second >= 16 && second <= 31) return true;
    return false;
  }
}
