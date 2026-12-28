// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';

import 'offline_nearby_send_safety_fakes.dart';

class _FakeHistory extends HistoryService {
  @override
  void onInit() {}
  @override
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {}
}

class _FakePaths extends PathProviderPlatform {
  _FakePaths(this.base);
  final String base;
  @override
  Future<String?> getApplicationDocumentsPath() async => base;
  @override
  Future<String?> getDownloadsPath() async => base;
}

/// Loopback TCP proxy between sender and receiver that can slow the upload
/// body, report forwarded bytes and flip one byte of it.
class UploadProxy {
  UploadProxy._(this._server, this.targetPort);
  final ServerSocket _server;
  final int targetPort;
  Duration delay = Duration.zero;
  int? corruptAtByte;
  int? triggerAtByte;
  void Function()? onTrigger;
  int uploadBytes = 0;

  /// Everything the sender uploaded, once a test sets it.
  List<int>? recorded;

  int get port => _server.port;

  static Future<UploadProxy> start(int targetPort) async {
    final proxy = UploadProxy._(
        await ServerSocket.bind(InternetAddress.loopbackIPv4, 0), targetPort);
    proxy._server.listen(proxy._accept);
    return proxy;
  }

  Future<void> _accept(Socket client) async {
    final target =
        await Socket.connect(InternetAddress.loopbackIPv4, targetPort);
    unawaited(target.done.catchError((_) {}));
    unawaited(client.done.catchError((_) {}));
    unawaited(target.cast<List<int>>().pipe(client).catchError((_) {}));
    var upload = false;
    var seen = 0;
    try {
      await for (final data in client) {
        final bytes = Uint8List.fromList(data);
        if (seen == 0) {
          upload = utf8
              .decode(bytes.take(24).toList(), allowMalformed: true)
              .startsWith('PUT /nearby/upload');
        }
        if (upload) {
          final at = corruptAtByte;
          if (at != null && at >= seen && at < seen + bytes.length) {
            bytes[at - seen] ^= 0xff;
          }
          seen += bytes.length;
          uploadBytes += bytes.length;
          recorded?.addAll(bytes);
          final trigger = triggerAtByte;
          if (trigger != null && seen >= trigger) {
            triggerAtByte = null;
            onTrigger?.call();
          }
          if (delay > Duration.zero) await Future<void>.delayed(delay);
        } else {
          seen += bytes.length;
        }
        target.add(bytes);
      }
    } catch (_) {
      // Either side hung up.
    } finally {
      await target.close().catchError((_) {});
      client.destroy();
    }
  }

  Future<void> close() => _server.close();
}

class StreamHarness {
  late final LocalNearbyService sender;
  late final LocalNearbyService receiver;
  late final Directory dir;
  late final Directory destination;
  late final UploadProxy proxy;
  late final LocalNearbyPeer peer;
  late final String senderPublicKey;
  var _counter = 0;

  static Future<StreamHarness> create({AuthService? auth}) async {
    final h = StreamHarness();
    Zap.reset();
    h.dir = await Directory.systemTemp.createTemp('nearby_stream_');
    h.destination = await Directory('${h.dir.path}/inbox').create();
    PathProviderPlatform.instance = _FakePaths(h.dir.path);
    Zap.put<SecureStorageService>(SendStorage());
    Zap.put<TransferRecoveryService>(SendRecovery());
    Zap.put<HistoryService>(_FakeHistory());
    Zap.put<ReceivePreferencesService>(ReceivePreferencesService());
    h.sender = LocalNearbyService(
        auth: auth ?? SendAuth(), deviceService: SendDevice());
    h.receiver = LocalNearbyService(
        auth: auth ?? SendAuth(), deviceService: SendDevice());
    final senderKey = await X25519().newKeyPair();
    final receiverKey = await X25519().newKeyPair();
    final senderPublic = await senderKey.extractPublicKey();
    final receiverPublic = await receiverKey.extractPublicKey();
    h.sender.debugSetIdentity(senderKey, senderPublic);
    h.receiver.debugSetIdentity(receiverKey, receiverPublic);
    h.senderPublicKey = base64UrlEncode(senderPublic.bytes);
    h.proxy = await UploadProxy.start(await h.receiver.debugStartReceiver());
    h.peer = LocalNearbyPeer(
      uid: 'receiver',
      displayName: 'Receiver',
      deviceId: 'device',
      publicKey: base64UrlEncode(receiverPublic.bytes),
      expiresAt: DateTime(2100),
      address: '127.0.0.1',
      port: h.proxy.port,
      visibility: 'own_device',
    );
    return h;
  }

  Future<void> dispose() async {
    await Future<void>.delayed(const Duration(milliseconds: 250)); // settle
    await proxy.close();
    sender.onClose();
    receiver.onClose();
    Zap.reset();
    await dir.delete(recursive: true);
  }

  /// Writes [size] bytes of repeatable pseudo-random data.
  Future<File> makeFile(int size) async {
    final random = Random(size);
    final bytes = Uint8List.fromList(
        List<int>.generate(size, (_) => random.nextInt(256)));
    return File('${dir.path}/src_${_counter++}.bin').writeAsBytes(bytes);
  }

  File temp(String transferId) =>
      File('${destination.path}/.zap-temp/$transferId.part');

  /// Registers the file on the receiver and returns the transfer ids.
  /// [sha256] is the digest the request declares up front; with
  /// [deferredSha256] false it is the only one the receiver checks.
  Future<({String requestId, String transferId, ShareableFile file})> offer(
      File source,
      {String? sha256,
      bool deferredSha256 = true}) async {
    final n = _counter++;
    final ids = (requestId: 'req_$n', transferId: 'tx_$n');
    final file = ShareableFile(
        name: 'payload.bin', size: await source.length(), path: source.path);
    await receiver.debugAcceptIncoming(
      requestId: ids.requestId,
      senderPublicKey: senderPublicKey,
      transferId: ids.transferId,
      fileName: 'payload.bin',
      fileSize: file.size,
      destinationDirectory: destination.path,
      sha256: sha256,
      deferredSha256: deferredSha256,
    );
    return (requestId: ids.requestId, transferId: ids.transferId, file: file);
  }

  Future<void> send(
    ({String requestId, String transferId, ShareableFile file}) offer, {
    bool forceLegacy = false,
    bool deferredSha256 = true,
    bool sealDigest = true,
  }) =>
      sender.debugSendFile(
        peer: peer,
        requestId: offer.requestId,
        file: offer.file,
        transferId: offer.transferId,
        forceLegacy: forceLegacy,
        deferredSha256: deferredSha256,
        sealDigest: sealDigest,
      );

  /// The received file, whatever name the duplicate policy gave it.
  Future<List<File>> received() async =>
      destination.list().where((e) => e is File).cast<File>().toList();
}
