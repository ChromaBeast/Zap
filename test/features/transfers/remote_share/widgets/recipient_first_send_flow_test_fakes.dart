part of 'recipient_first_send_flow_test.dart';

class _Auth extends Mock implements AuthService {}

class _Requests extends Mock implements TransferRequestService {}

class _Progress extends Mock implements TransferProgressService {}

class _WebRTC extends Mock implements WebRTCManager {}

class _Telemetry extends Mock implements TransferTelemetryService {}

class _Direct extends Mock implements DirectTransferService {}

class _Orchestration extends Mock implements TransferOrchestrationService {}

class _FirebaseAuth extends Mock implements FirebaseAuth {}

class _Firestore extends Mock implements FirebaseFirestore {}

class _Database extends Mock implements FirebaseDatabase {}

class _LocalDatabase extends Mock implements AppDatabase {}

class _Cipher extends Mock implements SensitiveDataCipherService {}

class _Friends extends FriendsService {
  _Friends()
      : super(
          auth: _FirebaseAuth(),
          firestore: _Firestore(),
          rtdb: _Database(),
          localDb: _LocalDatabase(),
          cipher: _Cipher(),
        );
  @override
  final friends = <Friend>[].signal;
}

class _Devices extends Mock implements DeviceService {
  @override
  final myDevices = <DeviceModel>[].signal;
}

class _Discovery extends Mock implements OfflineNearbyService {
  @override
  final nearbyPeers = <LocalNearbyPeer>[].signal;
}

// Exercise the real entry workflow and sheet, replacing only OS/network I/O.
class _Workflow extends RemoteShareWorkflow {
  _Workflow(_Auth auth, _Friends friends, _Devices devices)
      : super(
          authService: auth,
          friendsService: friends,
          deviceService: devices,
          requestService: _Requests(),
          progressService: _Progress(),
          webRTCManager: _WebRTC(),
          telemetry: _Telemetry(),
          directTransferService: _Direct(),
          orchestration: _Orchestration(),
        );

  final events = <String>[];
  final picker = Completer<bool>();

  @override
  Future<bool> pickFilesForSend({
    bool replaceSelection = true,
    bool allowRecentSuggestions = true,
  }) async {
    events.add('pick');
    final accepted = await picker.future;
    if (accepted) selectedFiles.add(_file);
    return accepted;
  }

  @override
  Future<void> sendFilesToFriendAndRemember(Friend friend) async {
    events.add('friend:${friend.id}');
  }

  @override
  Future<void> sendFilesToDeviceAndRemember(DeviceModel device) async {
    events.add('device:${device.id}');
  }

  @override
  Future<bool> sendSelectedFilesToNearbyPeer(OfflineNearbyPeer peer,
      {TransferSendMode? selectedMode}) async {
    events.add('nearby:${peer.deviceId}');
    return true;
  }
}
