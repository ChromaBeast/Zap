import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'raw_lan_peer.dart';

export 'raw_lan_peer.dart';

const ownerUid = 'owner';

class _User extends Fake implements User {
  @override
  String get uid => ownerUid;
}

class _Auth extends Fake implements AuthService {
  @override
  User? get currentUser => _User();
  @override
  String? get currentUserId => ownerUid;
  @override
  Stream<User?> get userChanges => const Stream<User?>.empty();
}

class _FirebaseAuth extends Fake implements FirebaseAuth {
  @override
  User? get currentUser => null;
}

class _Database extends Fake implements FirebaseDatabase {}

class _Device extends DeviceService {
  _Device(this._id, this._known)
      : super(auth: _FirebaseAuth(), db: _Database());
  final String _id;
  final List<DeviceModel> _known;
  late final _devices = AppSignalList<DeviceModel>(_known);
  @override
  String? get currentDeviceId => _id;
  @override
  AppSignalList<DeviceModel> get myDevices => _devices;
  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => true;
  @override
  Future<void> refreshNetworkContext({bool syncToDatabase = true}) async {}
}

class LoopbackPrefs extends Fake implements ReceivePreferencesService {
  LoopbackPrefs(this.directory);
  final String directory;
  DuplicateNamePolicy policy = DuplicateNamePolicy.rename;
  @override
  Future<String> initialDirectory() async => directory;
  @override
  DuplicateNamePolicy get duplicatePolicy => policy;
  @override
  bool get autoOpenOnReceive => false;
  @override
  void completeTransfer(String? transferId) {}
  @override
  void onInit() {}
  @override
  void onClose() {}
}

class LoopbackStorage extends StorageHealthService {
  bool enoughSpace = true;

  /// While set, the receiver holds every offer before deciding on it.
  Completer<void>? hold;
  @override
  Future<StorageHealthResult> checkIncomingCapacity({
    required String directoryPath,
    required int bytesNeeded,
  }) async {
    await hold?.future;
    return StorageHealthResult(writable: true, enoughSpace: enoughSpace);
  }
}

DeviceModel _deviceModel(String id, {int? port, String? key}) => DeviceModel(
      id: id,
      name: id == 'sender' ? 'Sender Phone' : 'Receiver Laptop',
      os: 'macos',
      lastSeen: DateTime.now(),
      isOnline: true,
      ipAddress: '127.0.0.1',
      lanDirectEnabled: port != null,
      lanDirectPort: port,
      lanDirectKey: key,
    );

/// A sender and a receiver [LanDirectTransportService] talking over a real
/// loopback socket, with the receiver saving into a temp directory.
class LanLoopback {
  LanLoopback._(
      this.directory, this.prefs, this.storage, this.sender, this.receiver,
      this.receiverDevices);

  final Directory directory;
  final LoopbackPrefs prefs;
  final LoopbackStorage storage;
  final LanDirectTransportService sender;
  final LanDirectTransportService receiver;

  /// The account's other devices, as the receiver sees them.
  final AppSignalList<DeviceModel> receiverDevices;

  /// [senderCancelRouter] and [receiverCancelRouter] stand in for the
  /// routers each side's app would inject.
  static Future<LanLoopback> start({
    TransferCancelRouter? senderCancelRouter,
    TransferCancelRouter? receiverCancelRouter,
  }) async {
    Zap.testMode = true;
    await Zap.reset();
    final directory = await Directory.systemTemp.createTemp('zap_lan_e2e');
    final prefs = Zap.put<ReceivePreferencesService>(
        LoopbackPrefs('${directory.path}/inbox')) as LoopbackPrefs;
    final storage =
        Zap.put<StorageHealthService>(LoopbackStorage()) as LoopbackStorage;
    final senderDevice = _deviceModel('sender');
    final receiverDevice = _Device('receiver', [senderDevice]);
    final receiver = LanDirectTransportService(
      authService: _Auth(),
      deviceService: receiverDevice,
      bindServer: () => ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
      cancelRouter: receiverCancelRouter,
    );
    await receiver.startHosting();
    final sender = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device('sender', const []),
      cancelRouter: senderCancelRouter,
    );
    return LanLoopback._(directory, prefs, storage, sender, receiver,
        receiverDevice.myDevices);
  }

  String get inbox => prefs.directory;
  int get port => receiver.hostingPort!;
  DeviceModel get target =>
      _deviceModel('receiver', port: port, key: receiver.localAuthKey);
  DeviceModel targetOn(int port) =>
      _deviceModel('receiver', port: port, key: receiver.localAuthKey);

  /// The real receiver's key, for a hand-driven receiver to impersonate it.
  Uint8List get receiverKey => base64Decode(receiver.localAuthKey);

  /// The receiver as a sender would see it with a stale or forged key.
  DeviceModel targetWithKey(String key) =>
      _deviceModel('receiver', port: port, key: key);

  Future<void> dispose() async {
    await receiver.stopHosting();
    await Zap.reset();
    // A receiver released mid-test (e.g. a held offer whose sender cancelled)
    // may still be creating its temp folder; retry rather than fail teardown.
    for (var attempt = 0;; attempt++) {
      try {
        if (await directory.exists()) await directory.delete(recursive: true);
        return;
      } on FileSystemException {
        if (attempt >= 20) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }
  }

  /// Leftover partial files in the receiver's temp folder.
  List<String> tempLeftovers() {
    final temp = Directory('$inbox/.zap-temp');
    if (!temp.existsSync()) return const [];
    return temp.listSync().map((e) => e.uri.pathSegments.last).toList();
  }

  /// Waits until the receiver has a transfer in [phase].
  Future<ActiveTransfer> receiverReaches(TransferUiPhase phase) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      final match =
          receiver.activeTransfers.where((t) => t.phase == phase).firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    throw TimeoutException('Receiver never reached $phase');
  }

  /// A hand-driven sender, for cases the real sender cannot produce, such as
  /// a lying checksum or a connection dropped halfway through a file.
  /// It authenticates with the receiver's real key unless [key] is given.
  Future<RawLanPeer> connectRaw({Uint8List? key}) async {
    final peer = await authenticate(key: key);
    expect((await peer.read())['accepted'], isTrue);
    return peer;
  }

  /// Authenticates and stops before reading the receiver's accepted frame.
  Future<RawLanPeer> authenticate({
    Uint8List? key,
    Map<String, Object?> hello = const {},
  }) async {
    final peer = await openRaw();
    final challenge = await peer.hello(fields: hello);
    expect(challenge['type'], 'auth_challenge');
    await peer.answer(challenge, key ?? base64Decode(receiver.localAuthKey));
    return peer;
  }

  /// A connected peer that has sent nothing yet.
  Future<RawLanPeer> openRaw() async =>
      RawLanPeer(await Socket.connect(InternetAddress.loopbackIPv4, port));
}
