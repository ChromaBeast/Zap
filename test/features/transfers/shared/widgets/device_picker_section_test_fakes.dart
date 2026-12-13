part of 'device_picker_section_test.dart';

mixin _Lifecycle on Fake implements Listenable {
  void onInit() {}
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class _User extends Fake implements fb.User {
  @override
  String get uid => 'me';
  @override
  String? get displayName => 'Me';
  @override
  String? get photoURL => null;
}

class _Auth extends Fake with _Lifecycle implements AuthService {
  @override
  fb.User? get currentUser => _User();
}

class _Devices extends Fake with _Lifecycle implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
  bool sameNetwork = true;
  @override
  String? get currentDeviceId => 'current';
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameNetwork;
}

class _Friends extends Fake with _Lifecycle implements FriendsService {
  @override
  final friends = <Friend>[].signal;
}

class _Nearby extends Fake with _Lifecycle implements OfflineNearbyService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
  int retries = 0;
  @override
  void startWatchingNearby() => retries++;
}

class _Native extends Fake
    with _Lifecycle
    implements NearbyNativeTransportService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
}

class _Workflow extends Fake with _Lifecycle implements RemoteShareWorkflow {
  @override
  final sendMode = TransferSendMode.auto.signal;
  @override
  final selectedFiles = <ShareableFile>[].signal;
  final sentNearby = <String>[];
  final sentDevices = <String>[];
  final friendSends = <String>[];
  bool pickResult = true;
  int pickCalls = 0;
  int sendFlows = 0;

  @override
  Future<void> beginUnifiedSendFlow() async => sendFlows++;
  @override
  Future<bool> pickFilesForSend(
      {bool replaceSelection = false,
      bool allowRecentSuggestions = true}) async {
    expect(replaceSelection, isTrue);
    expect(allowRecentSuggestions, isFalse);
    pickCalls++;
    if (pickResult) selectedFiles.add(ShareableFile(name: 'note', size: 1));
    return pickResult;
  }

  @override
  Future<bool> pickAndSendToDevice(DeviceModel device) async {
    sentDevices.add(device.id);
    return true;
  }

  @override
  Future<bool> sendSelectedFilesToNearbyPeer(LocalNearbyPeer peer,
      {TransferSendMode? selectedMode}) async {
    sentNearby.add(peer.deviceId);
    return true;
  }

  @override
  Future<void> sendFilesToFriendAndRemember(Friend friend) async {
    friendSends.add(friend.friendUserId);
  }
}
