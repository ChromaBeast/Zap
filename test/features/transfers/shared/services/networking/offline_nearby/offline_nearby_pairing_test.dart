import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_pairing.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'offline_nearby_stream_harness.dart';

class _Storage extends StorageHealthService {
  @override
  Future<StorageHealthResult> checkIncomingCapacity({
    required String directoryPath,
    required int bytesNeeded,
  }) async =>
      const StorageHealthResult(writable: true, enoughSpace: true);
}

/// Both test devices are signed in to the same account.
class _SameAccount extends Fake implements AuthService {
  @override
  User? get currentUser => _Me();
  @override
  String? get currentUserId => 'me';
}

class _Me extends Fake implements User {
  @override
  String get uid => 'me';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('verification code', () {
    final authKey = List<int>.generate(32, (i) => i);
    final senderNonce = OfflineNearbyPairing.newNonce();
    final receiverNonce = OfflineNearbyPairing.newNonce();
    String code({List<int>? s, List<int>? r, String id = 'req'}) =>
        OfflineNearbyPairing.verificationCode(authKey,
            requestId: id,
            senderNonce: s ?? senderNonce,
            receiverNonce: r ?? receiverNonce);

    test('is six digits and the same on both sides', () {
      expect(code(), matches(RegExp(r'^\d{6}$')));
      expect(code(), code());
    });

    test('changes with either nonce, so neither side can steer it', () {
      final others = {
        for (var i = 0; i < 8; i++) code(s: OfflineNearbyPairing.newNonce()),
        for (var i = 0; i < 8; i++) code(r: OfflineNearbyPairing.newNonce()),
      };
      expect(others.length, greaterThan(12));
      expect(code(id: 'other'), isNot(code()));
    });

    test('the commitment binds the sender to one nonce', () {
      final commitment = OfflineNearbyPairing.commitment(senderNonce);
      expect(OfflineNearbyPairing.commitmentMatches(commitment, senderNonce),
          isTrue);
      expect(
          OfflineNearbyPairing.commitmentMatches(
              commitment, OfflineNearbyPairing.newNonce()),
          isFalse);
      expect(
          OfflineNearbyPairing.commitmentMatches(null, senderNonce), isFalse);
    });

    test('nonces must be the right size', () {
      expect(OfflineNearbyPairing.decodeNonce('AAAA'), isNull);
      expect(OfflineNearbyPairing.decodeNonce(42), isNull);
      final encoded = OfflineNearbyPairing.encodeNonce(senderNonce);
      expect(OfflineNearbyPairing.decodeNonce(encoded), senderNonce);
    });

    test('public keys must be 32 bytes and secrets not all zero', () {
      expect(
          OfflineNearbyPairing.decodePublicKey(
              base64UrlEncode(List.filled(32, 9))),
          hasLength(32));
      expect(
          OfflineNearbyPairing.decodePublicKey(
              base64UrlEncode(List.filled(31, 9))),
          isNull);
      expect(OfflineNearbyPairing.decodePublicKey('%'), isNull);
      expect(OfflineNearbyPairing.isUsableSharedSecret(List.filled(32, 0)),
          isFalse);
      expect(
          OfflineNearbyPairing.isUsableSharedSecret(
              List.filled(32, 0)..[31] = 1),
          isTrue);
    });

    test('token comparison', () {
      expect(OfflineNearbyPairing.constantTimeEquals('abc', 'abc'), isTrue);
      expect(OfflineNearbyPairing.constantTimeEquals('abc', 'abd'), isFalse);
      expect(OfflineNearbyPairing.constantTimeEquals('abc', 'ab'), isFalse);
      expect(OfflineNearbyPairing.constantTimeEquals('', ''), isTrue);
    });
  });

  group('receiver admission', () {
    late StreamHarness h;
    setUp(() async {
      HttpOverrides.global = null; // the test binding stubs HTTP with 400s
      h = await StreamHarness.create(auth: _SameAccount());
      Zap.put<StorageHealthService>(_Storage());
    });
    tearDown(() => h.dispose());

    Map<String, dynamic> file(String id) => {
          'transferId': id,
          'fileName': 'note.txt',
          'fileSize': 4,
          'deferredSha256': true,
        };

    test('a request without a code commitment is refused unasked', () async {
      final result = await h.sender.debugPostRequest(
          peer: h.peer,
          requestId: 'req_plain',
          file: file('tx_plain'),
          withCommitment: false);
      expect(result.accepted, isEmpty);
      expect(result.error, 'code-commitment-required');
    });

    test('a request id is handled once', () async {
      await h.sender.debugPostRequest(
          peer: h.peer, requestId: 'req_twice', file: file('tx_a'));
      final repeat = await h.sender.debugPostRequest(
          peer: h.peer, requestId: 'req_twice', file: file('tx_b'));
      expect(repeat.accepted, isEmpty);
      expect(repeat.error, 'duplicate-request');
    });

    test('an overlong request id is refused and not remembered', () async {
      final result = await h.sender.debugPostRequest(
          peer: h.peer, requestId: 'r' * 257, file: file('tx_long'));
      expect(result.accepted, isEmpty);
      expect(result.error, 'invalid-request');
    });

    test('a negative file size is refused unasked', () async {
      final result = await h.sender.debugPostRequest(
          peer: h.peer,
          requestId: 'req_negative',
          file: file('tx_negative')..['fileSize'] = -4);
      expect(result.error, 'invalid-files');
    });

    test('a low-order public key is refused by both sides', () async {
      final zeroKey = base64UrlEncode(List.filled(32, 0));
      final client = HttpClient();
      addTearDown(() => client.close(force: true));
      final request = await client.postUrl(
          Uri.http('127.0.0.1:${h.proxy.port}', '/nearby/request'));
      final body = utf8.encode(
          jsonEncode({'requestId': 'req_zero', 'senderPublicKey': zeroKey}));
      request.headers.contentType = ContentType.json;
      request.contentLength = body.length;
      request.add(body);
      final response = await request.close();
      expect(response.statusCode, HttpStatus.badRequest);
      expect(await utf8.decoder.bind(response).join(),
          anyOf(contains('invalid-public-key'), contains('handshake-failed')));

      final forged = LocalNearbyPeer(
        uid: h.peer.uid,
        displayName: h.peer.displayName,
        deviceId: h.peer.deviceId,
        publicKey: zeroKey,
        expiresAt: h.peer.expiresAt,
        address: h.peer.address,
        port: h.peer.port,
        visibility: h.peer.visibility,
      );
      await expectLater(
          h.sender.debugPostRequest(
              peer: forged, requestId: 'req_forged', file: file('tx_f')),
          throwsA(anything));
    });

    test('claiming the same account no longer auto-accepts', () async {
      // Both test devices sign in as the same account. Before the fix the
      // receiver accepted this unasked; now its user is asked, and with no
      // one to answer here the request is declined.
      final result = await h.sender.debugPostRequest(
          peer: h.peer, requestId: 'req_claim', file: file('tx_claim'));
      expect(result.accepted, isEmpty);
      expect(result.error, isNull);
      expect(
          Directory('${h.destination.path}/.zap-temp').existsSync(), isFalse);
    });
  });
}
