part of 'transfer_automation_service_queue_test.dart';

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _user = _FakeUser(uid);
  final User _user;

  @override
  User? get currentUser => _user;

  @override
  void onInit() {}

  @override
  void onClose() {}
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;

  @override
  String get uid => _uid;
}

class _FakeDeviceService extends Fake implements DeviceService {
  _FakeDeviceService(List<DeviceModel> devices, {bool sameNetwork = true})
      : sameNetwork = sameNetwork {
    _devices.assignAll(devices);
  }

  final _devices = <DeviceModel>[].signal;
  bool sameNetwork;

  @override
  AppSignalList<DeviceModel> get myDevices => _devices;

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameNetwork;

  @override
  void onInit() {}

  @override
  void onClose() {}
}

class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {
  final sentFiles = <String>[];
  final sentDeviceIds = <String>[];

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    for (final file in files) {
      sentFiles.add(file.name);
      sentDeviceIds.add(device.id);
    }
  }

  @override
  void onInit() {}

  @override
  void onClose() {}
}
