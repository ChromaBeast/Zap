part of 'device_service.dart';

extension DeviceServiceUtils on DeviceService {
  String? _hashLocalNetworkPrefix(String? localNetworkPrefix) {
    if (localNetworkPrefix == null || localNetworkPrefix.isEmpty) return null;
    return sha256.convert(utf8.encode(localNetworkPrefix)).toString();
  }

  String? _deriveLocalNetworkPrefix(String? ipAddress) {
    if (ipAddress == null || ipAddress.isEmpty) return null;
    final match = RegExp(r'^(\d+\.\d+\.\d+)\.\d+$').firstMatch(ipAddress);
    return match?.group(1);
  }

  bool isLikelySameLocalNetwork(DeviceModel? device) {
    if (device == null) return false;
    final prefix = _currentLocalNetworkPrefix;
    if (prefix == null || prefix.isEmpty) return false;
    return device.isLikelySameLocalNetworkAs(prefix);
  }

  Future<DeviceModel?> fetchDeviceForUser(String uid, String deviceId) async {
    try {
      final snapshot = await _db.ref('users/$uid/devices/$deviceId').get();
      final raw = snapshot.value;
      if (raw is! Map) return null;
      return DeviceModel.fromJson(deviceId, raw);
    } catch (e) {
      Get.log(
          'DeviceService: fetchDeviceForUser failed for users/$uid/devices/$deviceId: $e');
      return null;
    }
  }

  void _listenToDevices(String uid) {
    _devicesSub?.cancel();
    _isLoading.value = true;
    final devicesRef = _db.ref('users/$uid/devices');
    devicesRef.keepSynced(true);

    _devicesSub = devicesRef.onValue.listen((event) {
      _isLoading.value = false;
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) {
        _myDevices.clear();
        return;
      }

      final devices = data.entries
          .map((e) {
            final rawDevice = e.value as Map<dynamic, dynamic>;
            return DeviceModel.fromJson(e.key as String, rawDevice);
          })
          .where((element) => element.id != _currentDeviceId)
          .toList();

      // Sort by last seen
      devices.sort((a, b) => b.lastSeen.compareTo(a.lastSeen));
      _myDevices.assignAll(devices);
    }, onError: (e) {
      _isLoading.value = false;
      _myDevices.clear();
      Get.log('DeviceService: listen failed for users/$uid/devices: $e');
    });
  }
}
