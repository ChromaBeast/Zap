import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';

/// Guards the control-channel payload model used by
/// `nearby_native_transport_service_payload.dart`. That handler decodes every
/// incoming BYTES payload as UTF-8 JSON and funnels it through
/// [NearbyNativePayloadMessage.fromMap]; malformed input must throw so the
/// handler's catch-and-drop keeps it off the transfer path.
void main() {
  group('deferred hash protocol', deferredHashProtocolTests);
  test('toMap -> fromMap round-trips every field', () {
    const message = NearbyNativePayloadMessage(
      type: 'file_meta',
      payloadId: 42,
      transferId: 'tid-1',
      fileName: 'report.pdf',
      relativePath: 'docs/report.pdf',
      size: 123456,
      sha256: 'abc123',
      status: 'completed',
      reason: 'ok',
    );

    final restored = NearbyNativePayloadMessage.fromMap(message.toMap());

    expect(restored.type, 'file_meta');
    expect(restored.payloadId, 42);
    expect(restored.transferId, 'tid-1');
    expect(restored.fileName, 'report.pdf');
    expect(restored.relativePath, 'docs/report.pdf');
    expect(restored.size, 123456);
    expect(restored.sha256, 'abc123');
    expect(restored.status, 'completed');
    expect(restored.reason, 'ok');
  });

  test('survives the JSON wire encoding the transport actually uses', () {
    const message = NearbyNativePayloadMessage(
      type: 'file_meta',
      payloadId: 7,
      transferId: 'tid-2',
      fileName: 'photo.png',
      size: 2048,
      sha256: 'deadbeef',
    );

    final bytes = utf8.encode(jsonEncode(message.toMap()));
    final decoded = NearbyNativePayloadMessage.fromMap(
      jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>,
    );

    expect(decoded.type, 'file_meta');
    expect(decoded.payloadId, 7);
    expect(decoded.transferId, 'tid-2');
    expect(decoded.fileName, 'photo.png');
    expect(decoded.size, 2048);
    expect(decoded.sha256, 'deadbeef');
  });

  test('coerces JSON numerics to int for payloadId and size', () {
    final message = NearbyNativePayloadMessage.fromMap(<String, dynamic>{
      'payloadId': 12.0,
      'size': 1024.0,
    });
    expect(message.payloadId, isA<int>());
    expect(message.payloadId, 12);
    expect(message.size, isA<int>());
    expect(message.size, 1024);
  });

  test('missing fields stay null and are omitted by toMap', () {
    final message = NearbyNativePayloadMessage.fromMap(<String, dynamic>{
      'type': 'file_result',
      'status': 'failed',
    });
    expect(message.payloadId, isNull);
    expect(message.transferId, isNull);
    expect(message.sha256, isNull);

    final map = NearbyNativePayloadMessage(type: 'ping').toMap();
    expect(map.keys, contains('type'));
    expect(map.containsKey('payloadId'), isFalse);
    expect(map.containsKey('sha256'), isFalse);
  });

  test('raw passthrough exposes sender fields via operator []', () {
    // file_meta handling reads senderUid/senderDeviceId straight off raw.
    final message = NearbyNativePayloadMessage.fromMap(<String, dynamic>{
      'type': 'file_meta',
      'payloadId': 3,
      'senderUid': 'uid-9',
      'senderDeviceId': 'dev-8',
    });
    expect(message['senderUid'], 'uid-9');
    expect(message['senderDeviceId'], 'dev-8');
    expect(message.raw['senderUid'], 'uid-9');
  });

  test('non-empty raw wins in toMap', () {
    final raw = <String, dynamic>{
      'type': 'file_meta',
      'payloadId': 5,
      'unknownFutureField': 'kept',
    };
    expect(NearbyNativePayloadMessage.fromMap(raw).toMap(), same(raw));
  });

  test('wrong-typed payloadId throws TypeError, never a silent misparse', () {
    // The service wraps fromMap in try/catch precisely for this; if this ever
    // stops throwing, corrupt payloads could flow into the transfer path.
    expect(
      () => NearbyNativePayloadMessage.fromMap(<String, dynamic>{
        'payloadId': 'not-a-number',
      }),
      throwsA(isA<TypeError>()),
    );
    expect(
      () => NearbyNativePayloadMessage.fromMap(<String, dynamic>{
        'size': 'big',
      }),
      throwsA(isA<TypeError>()),
    );
  });

  test('malformed wire JSON fails before fromMap, as the handler assumes', () {
    // Both failure shapes below are caught-and-dropped by _onPayloadReceived.
    expect(() => jsonDecode('{not-json'), throwsFormatException);
    // Valid JSON that is not an object must also fail the `as Map` narrow.
    expect(() => jsonDecode('["not","an","object"]') as Map<String, dynamic>,
        throwsA(isA<TypeError>()));
  });
}

void deferredHashProtocolTests() {
  test('hello carries the deferred-hash capability', () {
    final hello = NearbyNativePayloadMessage.fromMap(
        jsonDecode(jsonEncode(NearbyNativeProtocol.helloMessage()))
            as Map<String, dynamic>);
    expect(hello.type, NearbyNativeProtocol.hello);
    expect(hello.caps, contains(NearbyNativeProtocol.deferredHashCap));
  });

  test('file_meta marks a deferred hash; legacy meta does not', () {
    final deferred = NearbyNativePayloadMessage.fromMap(
        {'type': 'file_meta', 'payloadId': 1, 'hash': 'deferred'});
    expect(deferred.hasDeferredHash, isTrue);
    expect(deferred.sha256, isNull);
    final legacy = NearbyNativePayloadMessage.fromMap(
        {'type': 'file_meta', 'payloadId': 1, 'sha256': 'abc'});
    expect(legacy.hasDeferredHash, isFalse);
    expect(legacy.caps, isEmpty);
  });

  test('file_digest round-trips and omits a missing checksum', () {
    final digest = NearbyNativePayloadMessage.fromMap(
        NearbyNativeProtocol.digestMessage(9, 'beef'));
    expect(digest.type, NearbyNativeProtocol.fileDigest);
    expect(digest.payloadId, 9);
    expect(digest.sha256, 'beef');
    expect(NearbyNativeProtocol.digestMessage(9, null).containsKey('sha256'),
        isFalse);
  });

  test('non-list caps are ignored rather than misparsed', () {
    expect(NearbyNativePayloadMessage.fromMap({'caps': 'x'}).caps, isEmpty);
  });

  test('digest timeout grows with file size above the floor', () {
    const timings = NearbyNativeTimings();
    expect(timings.digestTimeout(0), const Duration(seconds: 30));
    expect(
        timings.digestTimeout(100 * 1024 * 1024), const Duration(seconds: 40));
  });
}
