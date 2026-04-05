part of 'device_service.dart';

class _DeviceNetworkContext {
  final String? ipAddress;
  final String? localNetworkPrefix;

  const _DeviceNetworkContext({
    required this.ipAddress,
    required this.localNetworkPrefix,
  });
}

extension DeviceServiceNetworkContext on DeviceService {
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {
    final context = await _captureNetworkContext();
    final previousIpAddress = _currentIpAddress;
    final previousPrefix = _currentLocalNetworkPrefix;
    _currentIpAddress = context.ipAddress;
    final nextPrefix = context.localNetworkPrefix;
    final hasChanged =
        context.ipAddress != previousIpAddress || nextPrefix != previousPrefix;
    _currentLocalNetworkPrefix = nextPrefix;
    if (!syncToDatabase || !hasChanged) {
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
      final ipAddress = await info.getWifiIP();
      return _DeviceNetworkContext(
        ipAddress: ipAddress,
        localNetworkPrefix: _deriveLocalNetworkPrefix(ipAddress),
      );
    } catch (error) {
      Get.log('DeviceService: refreshNetworkContext failed: $error');
      return const _DeviceNetworkContext(
        ipAddress: null,
        localNetworkPrefix: null,
      );
    }
  }
}
