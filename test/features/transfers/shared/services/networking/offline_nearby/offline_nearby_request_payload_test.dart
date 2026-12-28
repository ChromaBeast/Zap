import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_request_payload.dart';

void main() {
  test('a peer reply is read whole up to the limit and refused beyond it',
      () async {
    Stream<List<int>> body(int chunks) => Stream.fromIterable(
        [for (var i = 0; i < chunks; i++) utf8.encode('ab')]);
    expect(await readNearbyReply(body(2), maxBytes: 4), 'abab');
    await expectLater(readNearbyReply(body(3), maxBytes: 4),
        throwsA(isA<FormatException>()));
  });

  group('header validation', () {
    test('accepts a bounded JSON request', () {
      expect(
        () => OfflineNearbyRequestPayload.validateHeaders(
          contentLength: 10,
          contentType: ContentType.json.mimeType,
          maxContentLength: 20,
        ),
        returnsNormally,
      );
    });

    test('rejects missing length, oversized, and wrong content type', () {
      void expectCode(void Function() action, String code, int status) {
        final error = expectThrows<OfflineNearbyJsonRequestException>(action);
        expect(error.errorCode, code);
        expect(error.statusCode, status);
      }

      expectCode(
        () => OfflineNearbyRequestPayload.validateHeaders(
          contentLength: 0,
          contentType: ContentType.json.mimeType,
          maxContentLength: 20,
        ),
        'missing-content-length',
        HttpStatus.badRequest,
      );
      expectCode(
        () => OfflineNearbyRequestPayload.validateHeaders(
          contentLength: 21,
          contentType: ContentType.json.mimeType,
          maxContentLength: 20,
        ),
        'payload-too-large',
        HttpStatus.requestEntityTooLarge,
      );
      expectCode(
        () => OfflineNearbyRequestPayload.validateHeaders(
          contentLength: 10,
          contentType: ContentType.text.mimeType,
          maxContentLength: 20,
        ),
        'invalid-content-type',
        HttpStatus.badRequest,
      );
    });
  });

  group('body decoding', () {
    test('decodes a JSON object with nested values', () {
      expect(
        OfflineNearbyRequestPayload.decodeBody('{"files":[{"size":4}]}'),
        {
          'files': [
            {'size': 4},
          ],
        },
      );
    });

    test('rejects malformed and non-object JSON', () {
      for (final body in ['{bad', '[]', 'null', '"text"']) {
        final error = expectThrows<OfflineNearbyJsonRequestException>(
          () => OfflineNearbyRequestPayload.decodeBody(body),
        );
        expect(error.statusCode, HttpStatus.badRequest);
        expect(error.errorCode, anyOf('invalid-json', 'invalid-payload'));
      }
    });
  });
}

T expectThrows<T extends Object>(void Function() action) {
  try {
    action();
  } catch (error) {
    expect(error, isA<T>());
    return error as T;
  }
  fail('Expected $T');
}
