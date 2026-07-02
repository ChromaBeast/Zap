import 'package:file_picker/file_picker.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

class FakeAuthGateway implements SmartTransferAuthGateway {
  @override
  String? currentUserId;
}

class FakeDeviceGateway implements SmartTransferDeviceGateway {
  int refreshCalls = 0;
  String? deviceId = 'device-1';
  String? localNetworkPrefix = '192.168.1';
  DeviceModel? fetchedDevice;
  bool sameLocalNetwork = false;
  List<DeviceModel> myDevicesList = [];

  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {
    refreshCalls += 1;
  }

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameLocalNetwork;

  @override
  Future<DeviceModel?> fetchDeviceForUser(String uid, String deviceId) async {
    return fetchedDevice;
  }

  @override
  String? get currentDeviceId => deviceId;

  @override
  String? get currentLocalNetworkPrefix => localNetworkPrefix;

  @override
  List<DeviceModel> get myDevices => myDevicesList;
}

class FakeLocalGateway implements SmartTransferLocalGateway {
  int startWatchingCalls = 0;
  int startOwnPresenceCalls = 0;
  bool sendSucceeds = true;
  LocalNearbyPeer? devicePeer;
  LocalNearbyPeer? userPeer;
  final sentPeers = <LocalNearbyPeer>[];

  @override
  void startWatchingNearby() => startWatchingCalls += 1;

  @override
  Future<void> startOwnDevicePresence() async => startOwnPresenceCalls += 1;

  @override
  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  }) async =>
      devicePeer;

  @override
  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) async =>
      userPeer;

  @override
  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  }) async {
    sentPeers.add(peer);
    return sendSucceeds;
  }

  @override
  Future<void> cancelTransfer(String transferId) async {}
}

class FakeRemoteGateway implements SmartTransferRemoteGateway {
  int deviceBatchCalls = 0;
  int friendBatchCalls = 0;

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async =>
      deviceBatchCalls += 1;

  @override
  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) async =>
      friendBatchCalls += 1;

  @override
  Future<void> cancelTransfer(String transferId) async {}
}

DeviceModel sampleDevice() => DeviceModel(
      id: 'device-2',
      name: 'Pixel Tablet',
      os: 'android',
      lastSeen: DateTime.now(),
      isOnline: true,
    );

Friend sampleFriend() => Friend(
      id: 'friend-1',
      userId: 'me',
      friendUserId: 'friend-1',
      friendEmail: 'friend@example.com',
      friendDisplayName: 'Friend',
      addedAt: DateTime.now(),
      isOnline: true,
    );

LocalNearbyPeer samplePeer({
  required String uid,
  required String deviceId,
  String visibility = 'own_device',
}) =>
    LocalNearbyPeer(
      uid: uid,
      displayName: 'Nearby Peer',
      deviceId: deviceId,
      publicKey: 'public-key',
      expiresAt: DateTime.now().add(const Duration(minutes: 1)),
      address: '192.168.1.8',
      port: 41541,
      visibility: visibility,
    );

ShareableFile sampleFile() => ShareableFile.fromPlatformFile(
      PlatformFile(
        name: 'sample.txt',
        size: 12,
        path: '/tmp/sample.txt',
      ),
    );
