import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_file_copier.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/nearby_permissions.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog.dart';

import 'lan_loopback_harness.dart';

const peerId = 'peer-endpoint';

/// The receiver's own id for a transfer the peer calls [remoteId].
String localId(String remoteId) => 'nearby_in_${peerId}_$remoteId';

String sha256Hex(List<int> bytes) => sha256.convert(bytes).toString();

class _User extends Fake implements User {
  @override
  String get uid => 'me';
  @override
  String? get displayName => 'Me';
}

class _Auth extends Fake implements AuthService {
  @override
  User get currentUser => _User();
  @override
  String? get currentUserId => 'me';
}

class _Devices extends Fake implements DeviceService {
  @override
  String get currentDeviceId => 'this-device';
  @override
  AppSignalList<DeviceModel> get myDevices => <DeviceModel>[].signal;
}

class _Permissions extends Fake implements NearbyPermissions {
  @override
  Future<NearbyBlocker> request() async => NearbyBlocker.none;
}

class _Prefs extends LoopbackPrefs {
  _Prefs(super.directory);
  @override
  void remember(
      {required String destinationDirectory,
      required DuplicateNamePolicy duplicatePolicy}) {}
}

/// Copies the "content URI" (a plain path here) and hashes the copy, like the
/// Android one-pass copier.
class FakeCopier extends NearbyNativeFileCopier {
  int calls = 0;
  final discarded = <String>[];

  /// While set, a copy waits for it, then throws [error] if one is set.
  Completer<void>? gate;
  Object? error;

  @override
  Future<String> copyAndHash(String sourceUri, String destinationPath) async {
    calls++;
    await gate?.future;
    if (error != null) throw error!;
    final bytes = await File(sourceUri).readAsBytes();
    await File(destinationPath).writeAsBytes(bytes);
    await File(sourceUri).delete();
    return sha256Hex(bytes);
  }

  @override
  Future<void> discard(String sourceUri) async => discarded.add(sourceUri);
}

class FakeNearby extends Fake implements Nearby {
  /// Whether the peer answers a connection with a deferred-hash `hello`.
  bool peerSendsHello = false;

  /// The ids of an offer whose last part is not sent yet.
  final _offered = <String>[];

  /// How a peer that said hello answers a whole offer: the ids it takes out of
  /// those offered, or null to stay silent.
  List<String>? Function(List<String> offered) answerOffer = (ids) => ids;
  final cancelled = <int>[];
  final disconnected = <String>[];
  final sent = <Map<String, dynamic>>[];
  final events = <String>[];
  OnPayloadReceived? received;
  OnPayloadTransferUpdate? updates;
  late OnConnectionInitiated initiated;
  late OnDisconnected _disconnected;
  String advertisedName = '';

  /// The connection to [id] drops.
  void disconnect(String id) => _disconnected(id);
  var _nextBytesId = 1000;

  Iterable<Map<String, dynamic>> sentOfType(String type) =>
      sent.where((m) => m['type'] == type);

  /// Platform events arrive on separate event-loop turns; so do these.
  Future<void> deliver(Map<String, dynamic> message) async {
    received!(
        peerId,
        Payload(
          id: _nextBytesId++,
          type: PayloadType.BYTES,
          bytes: Uint8List.fromList(utf8.encode(jsonEncode(message))),
        ));
    await Future<void>.delayed(Duration.zero);
  }

  Future<void> deliverFile(int payloadId, String uri, int size) async {
    received!(peerId, Payload(id: payloadId, type: PayloadType.FILE, uri: uri));
    await Future<void>.delayed(Duration.zero);
    updates!(
        peerId,
        PayloadTransferUpdate(
          id: payloadId,
          bytesTransferred: size,
          totalBytes: size,
          status: PayloadStatus.SUCCESS,
        ));
    await Future<void>.delayed(Duration.zero);
  }

  @override
  Future<bool> startAdvertising(String userNickName, Strategy strategy,
      {required OnConnectionInitiated onConnectionInitiated,
      required OnConnectionResult onConnectionResult,
      required OnDisconnected onDisconnected,
      String serviceId = ''}) async {
    advertisedName = userNickName;
    initiated = onConnectionInitiated;
    _disconnected = onDisconnected;
    return true;
  }

  @override
  Future<bool> startDiscovery(String userNickName, Strategy strategy,
          {required OnEndpointFound onEndpointFound,
          required OnEndpointLost onEndpointLost,
          String serviceId = ''}) async =>
      true;
  @override
  Future<void> stopAdvertising() async {}
  @override
  Future<void> stopDiscovery() async {}
  @override
  Future<void> stopAllEndpoints() async {}

  @override
  Future<bool> requestConnection(String userNickName, String endpointId,
      {required OnConnectionInitiated onConnectionInitiated,
      required OnConnectionResult onConnectionResult,
      required OnDisconnected onDisconnected}) async {
    onConnectionInitiated(endpointId, ConnectionInfo('Peer', 'tok', false));
    onConnectionResult(endpointId, Status.CONNECTED);
    if (peerSendsHello) await deliver(NearbyNativeProtocol.helloMessage());
    return true;
  }

  @override
  Future<bool> acceptConnection(String endpointId,
      {required OnPayloadReceived onPayLoadRecieved,
      OnPayloadTransferUpdate? onPayloadTransferUpdate}) async {
    received = onPayLoadRecieved;
    updates = onPayloadTransferUpdate;
    return true;
  }

  @override
  Future<int> sendFilePayload(String endpointId, String filePath) async {
    events.add('file');
    return 7;
  }

  @override
  Future<void> sendBytesPayload(String endpointId, Uint8List bytes) async {
    final message = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
    events.add(message['type'] as String);
    sent.add(message);
    if (message['type'] == NearbyNativeProtocol.offer) {
      _offered.addAll([
        for (final file in message['files'] as List)
          (file as Map)['transferId'] as String,
      ]);
      if (message['last'] != true) return;
      final ids = [..._offered];
      _offered.clear();
      final accepted = answerOffer(ids);
      if (accepted == null) return;
      unawaited(deliver(NearbyNativeProtocol.offerAnswerMessage(
          message['offerId'] as String, accepted)));
    }
  }

  @override
  Future<void> cancelPayload(int payloadId) async => cancelled.add(payloadId);
  @override
  Future<void> disconnectFromEndpoint(String endpointId) async =>
      disconnected.add(endpointId);
}

class TestNative extends NearbyNativeTransportService {
  TestNative(FakeNearby nearby, {super.fileCopier, super.timings})
      : super(
          authService: _Auth(),
          deviceService: _Devices(),
          nearby: nearby,
          permissions: _Permissions(),
        );
  @override
  bool get isSupportedPlatform => true;
}

/// Registers receive-side services saving into a temp inbox.
Future<Directory> setUpReceiver() async {
  Zap.testMode = true;
  await Zap.reset();
  final dir = await Directory.systemTemp.createTemp('zap_nearby_hash');
  final prefs = _Prefs('${dir.path}/inbox');
  Zap.put<ReceivePreferencesService>(prefs);
  // The user accepts each prompt into the inbox.
  NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt =
      (files, code) async => TransferAcceptDecision(
            acceptedFileIds: [for (final file in files) file.id],
            destinationDirectory: '${dir.path}/inbox',
            duplicatePolicy: prefs.duplicatePolicy,
          );
  // The user confirms each code.
  NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode =
      (code) async => true;
  Zap.put<StorageHealthService>(LoopbackStorage());
  return dir;
}

Future<T> waitFor<T>(T? Function() probe) async {
  final deadline = DateTime.now().add(const Duration(seconds: 10));
  while (DateTime.now().isBefore(deadline)) {
    final value = probe();
    if (value != null) return value;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  throw TimeoutException('condition never met');
}

/// Clears the prompt answers [setUpReceiver] installed.
Future<void> tearDownReceiver(Directory dir) async {
  NearbyNativeTransportServiceIncomingAccept.debugAcceptPrompt = null;
  NearbyNativeTransportServiceOutgoingOffers.debugConfirmCode = null;
  await Zap.reset();
  if (await dir.exists()) await dir.delete(recursive: true);
}
