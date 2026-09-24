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

  void _listenToDevices(String uid) {
    for (final sub in _deviceSubs) {
      sub.cancel();
    }
    _deviceSubs.clear();
    _devicesById.clear();
    _myDevices.clear();
    _isLoading.value = true;
    final devicesRef = _db.ref('users/$uid/devices');
    _deviceSubs.add(devicesRef.onChildAdded.listen(
      (event) => _applyDeviceChildEvent(uid, event),
      onError: (Object error) => _handleDeviceListenerError(uid, error),
    ));
    _deviceSubs.add(devicesRef.onChildChanged.listen(
      (event) => _applyDeviceChildEvent(uid, event),
      onError: (Object error) => _handleDeviceListenerError(uid, error),
    ));
    _deviceSubs.add(devicesRef.onChildRemoved.listen(
      (event) => _applyDeviceChildEvent(uid, event, removed: true),
      onError: (Object error) => _handleDeviceListenerError(uid, error),
    ));
    _isLoading.value = false;
  }

  void _applyDeviceChildEvent(
    String uid,
    DatabaseEvent event, {
    bool removed = false,
  }) {
    if (_auth.currentUser?.uid != uid) return;
    final id = event.snapshot.key;
    if (id == null) return;
    if (removed || id == _currentDeviceId) {
      _devicesById.remove(id);
    } else {
      final raw = event.snapshot.value;
      if (raw is! Map) {
        _devicesById.remove(id);
      } else {
        _devicesById[id] = DeviceModel.fromJson(
          id,
          Map<dynamic, dynamic>.from(raw),
        );
      }
    }
    final devices = _devicesById.values.toList()
      ..sort((a, b) => b.lastSeen.compareTo(a.lastSeen));
    _myDevices.assignAll(devices);
  }

  void _handleDeviceListenerError(String uid, Object error) {
    if (_auth.currentUser?.uid != uid) return;
    _isLoading.value = false;
    Zap.log(
        'DeviceService: child listeners failed for users/$uid/devices: $error');
  }
}
