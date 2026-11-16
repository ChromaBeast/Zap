import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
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
  @override
  String? get currentDeviceId => _id;
  @override
  AppSignalList<DeviceModel> get myDevices => _known.signal;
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

DeviceModel _deviceModel(String id, {int? port}) => DeviceModel(
      id: id,
      name: id == 'sender' ? 'Sender Phone' : 'Receiver Laptop',
      os: 'macos',
      lastSeen: DateTime.now(),
      isOnline: true,
      ipAddress: '127.0.0.1',
      lanDirectEnabled: port != null,
      lanDirectPort: port,
    );

/// A sender and a receiver [LanDirectTransportService] talking over a real
/// loopback socket, with the receiver saving into a temp directory.
class LanLoopback {
  LanLoopback._(
      this.directory, this.prefs, this.storage, this.sender, this.receiver);

  final Directory directory;
  final LoopbackPrefs prefs;
  final LoopbackStorage storage;
  final LanDirectTransportService sender;
  final LanDirectTransportService receiver;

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
    final receiver = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device('receiver', [senderDevice]),
      bindServer: () => ServerSocket.bind(InternetAddress.loopbackIPv4, 0),
      cancelRouter: receiverCancelRouter,
    );
    await receiver.startHosting();
    final sender = LanDirectTransportService(
      authService: _Auth(),
      deviceService: _Device('sender', const []),
      cancelRouter: senderCancelRouter,
    );
    return LanLoopback._(directory, prefs, storage, sender, receiver);
  }

  String get inbox => prefs.directory;
  int get port => receiver.hostingPort!;
  DeviceModel get target => _deviceModel('receiver', port: port);
  DeviceModel targetOn(int port) => _deviceModel('receiver', port: port);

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
  Future<RawLanPeer> connectRaw() async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, port);
    final peer = RawLanPeer(socket);
    peer.send({
      'type': 'hello',
      'version': receiver.protocolVersion,
      'senderUid': ownerUid,
      'senderDeviceId': 'sender',
      'targetDeviceId': 'receiver',
    });
    expect((await peer.read())['accepted'], isTrue);
    return peer;
  }
}

class RawLanPeer {
  RawLanPeer(this.socket) {
    socket.listen(_buffer.addAll,
        onDone: () => _closed = true, onError: (Object _) => _closed = true);
  }

  final Socket socket;
  final _buffer = <int>[];
  var _closed = false;

  void send(Map<String, Object?> frame) {
    final payload = utf8.encode(jsonEncode(frame));
    socket
        .add((ByteData(4)..setUint32(0, payload.length)).buffer.asUint8List());
    socket.add(payload);
  }

  Future<Map<String, dynamic>> read() async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      if (_buffer.length >= 4) {
        final length =
            ByteData.sublistView(Uint8List.fromList(_buffer.sublist(0, 4)))
                .getUint32(0);
        if (_buffer.length >= 4 + length) {
          final body = utf8.decode(_buffer.sublist(4, 4 + length));
          _buffer.removeRange(0, 4 + length);
          return jsonDecode(body) as Map<String, dynamic>;
        }
      }
      if (_closed) throw StateError('Receiver closed the connection');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw TimeoutException('No frame from receiver');
  }

  /// Reads exactly [length] raw bytes (a file body, not a frame).
  Future<List<int>> readRaw(int length) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      if (_buffer.length >= length) {
        final bytes = _buffer.sublist(0, length);
        _buffer.removeRange(0, length);
        return bytes;
      }
      if (_closed) throw StateError('Peer closed the connection');
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    throw TimeoutException('No body from peer');
  }

  /// Offers a file and returns the receiver's decision frame.
  Future<Map<String, dynamic>> offer(String name, List<int> bytes,
      {String? sha256Override}) {
    send({
      'type': 'file_offer',
      'transferId': 'raw_$name',
      'fileName': name,
      'size': bytes.length,
      'sha256': sha256Override ?? sha256.convert(bytes).toString(),
    });
    return read();
  }
}
