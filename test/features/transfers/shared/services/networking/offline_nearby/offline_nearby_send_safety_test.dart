import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'offline_nearby_send_safety_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LocalNearbyService service;
  late LocalNearbyPeer peer;
  late SendHttp http;
  late Directory directory;
  late ShareableFile file;
  late SendRecovery recovery;
  setUpAll(() async {
    await initTestStorage('nearby_send_safety');
    await GetStorage.init();
  });
  setUp(() async {
    Zap.reset();
    Zap.put<SecureStorageService>(SendStorage());
    recovery = SendRecovery();
    Zap.put<TransferRecoveryService>(recovery);
    service = LocalNearbyService(auth: SendAuth(), deviceService: SendDevice());
    final key = await X25519().newKeyPair();
    peer = LocalNearbyPeer(
      uid: 'receiver',
      displayName: 'Receiver',
      deviceId: 'device',
      publicKey: base64UrlEncode((await key.extractPublicKey()).bytes),
      expiresAt: DateTime(2100),
      address: '127.0.0.1',
      port: 41541,
      visibility: 'own_device',
    );
    directory = await Directory.systemTemp.createTemp('nearby_send_');
    final source =
        await File('${directory.path}/sample.txt').writeAsString('x');
    file = ShareableFile(name: 'sample.txt', size: 1, path: source.path);
    http = SendHttp(
        () => service.activeTransfers.map((transfer) => transfer.id).toList());
  });
  tearDown(() async {
    service.onClose();
    Zap.reset();
    await directory.delete(recursive: true);
  });
  Future<NearbySendResult> send({bool friend = false}) =>
      HttpOverrides.runZoned(
        () => friend
            ? OfflineNearbySend(service).sendFilesToPeerWithResult(peer, [file],
                silentFailure: true,
                friendSessionId: 'session',
                friendSecret: base64UrlEncode(List.filled(32, 1)))
            : service.sendFilesToPeerWithResult(peer, [file],
                silentFailure: true),
        createHttpClient: (_) => http,
      );

  test('receiver rejection is terminal before upload', () async {
    http.reject = true;
    final result = await send();
    expect(result.status, NearbySendStatus.rejected);
    expect(result.terminalFailure, isTrue);
    expect(http.uploads, 0);
  });

  test('receiver refusal reports its code and stays safe for fallback',
      () async {
    http.refusalCode = 'friend-session-invalid';
    final result = await send(friend: true);
    expect(result.status, NearbySendStatus.safeFailure);
    expect(result.detail, contains('friend-session-invalid'));
    expect(http.uploads, 0);
  });

  test('dismissed sender verification is terminal before upload', () async {
    final result = await send();
    expect(result.status, NearbySendStatus.cancelled);
    expect(result.terminalFailure, isTrue);
    expect(http.uploads, 0);
  });

  test('refused connection remains safe for fallback', () async {
    http.requestError =
        SocketException('Refused', osError: OSError('Refused', 61));
    final result = await send();
    expect(result.status, NearbySendStatus.safeFailure);
    expect(result.terminalFailure, isFalse);
    expect(http.uploads, 0);
  });

  test('safe failure leaves no Retry card or recovery job to resend',
      () async {
    // The caller reroutes this batch; a nearby Retry would deliver it twice.
    http.requestError =
        SocketException('Refused', osError: OSError('Refused', 61));
    final result = await send();
    expect(result.terminalFailure, isFalse);
    expect(service.activeTransfers, isEmpty);
    expect(recovery.saved, isEmpty);
  });

  test('terminal failure keeps its Retry card and recovery job', () async {
    http.requestError = SocketException('Reset', osError: OSError('Reset', 54));
    final result = await send();
    expect(result.terminalFailure, isTrue);
    expect(service.activeTransfers.single.actionLabel, isNotNull);
    expect(recovery.saved, hasLength(1));
  });

  test('lost request response cannot mask receiver rejection', () async {
    http.requestError = SocketException('Reset', osError: OSError('Reset', 54));
    final result = await send();
    expect(result.terminalFailure, isTrue);
    expect(http.uploads, 0);
  });

  test('upload error after request bytes are sent is terminal', () async {
    http.uploadError = SocketException('Acknowledgement lost');
    final result = await send(friend: true);
    expect(result.status, NearbySendStatus.partialFailure);
    expect(result.terminalFailure, isTrue);
    expect(http.uploads, 1);
  });
}
