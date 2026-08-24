import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';

void main() {
  TransferRequestNotificationPayload buildRequest() =>
      const TransferRequestNotificationPayload(
        requestId: 'req-1',
        senderId: 'sender-1',
        senderDeviceId: 'device-1',
        senderName: 'Alice',
        filename: 'report.pdf',
        recipientUid: 'uid-9',
        recipientDeviceId: 'device-9',
        fileCount: 3,
        totalSize: 2048,
      );

  group('TransferRequestNotificationPayload serialization', () {
    test('toJson/fromMap roundtrip preserves every field', () {
      final restored =
          TransferRequestNotificationPayload.fromMap(buildRequest().toJson());

      expect(restored.type, TransferRequestNotificationPayload.typeValue);
      expect(restored.requestId, 'req-1');
      expect(restored.senderId, 'sender-1');
      expect(restored.senderDeviceId, 'device-1');
      expect(restored.senderName, 'Alice');
      expect(restored.filename, 'report.pdf');
      expect(restored.recipientUid, 'uid-9');
      expect(restored.recipientDeviceId, 'device-9');
      expect(restored.fileCount, 3);
      expect(restored.totalSize, 2048);
    });

    test('two payloads parsed from identical json have equal fields', () {
      final json = buildRequest().toJsonString();
      final a = NotificationPayload.tryParse(json);
      final b = NotificationPayload.tryParse(json);

      expect(a, isA<TransferRequestNotificationPayload>());
      expect(b, isA<TransferRequestNotificationPayload>());
      final ra = a! as TransferRequestNotificationPayload;
      final rb = b! as TransferRequestNotificationPayload;
      expect(ra.requestId, rb.requestId);
      expect(ra.senderId, rb.senderId);
      expect(ra.senderName, rb.senderName);
      expect(ra.filename, rb.filename);
      expect(ra.fileCount, rb.fileCount);
      expect(ra.totalSize, rb.totalSize);
    });

    test('fromJson via jsonEncode roundtrip keeps type dispatch', () {
      final decoded =
          jsonDecode(buildRequest().toJsonString()) as Map<String, dynamic>;
      final parsed = NotificationPayload.fromMap(decoded);

      expect(parsed, isA<TransferRequestNotificationPayload>());
      expect(parsed.type, TransferRequestNotificationPayload.typeValue);
    });

    test('num fields coerce doubles and omit null optionals in json', () {
      final payload = TransferRequestNotificationPayload.fromMap({
        'type': 'transfer_request',
        'senderName': 'Bob',
        'filename': 'a.bin',
        'fileCount': 2.0,
        'totalSize': 1024.7,
      });

      expect(payload.fileCount, 2);
      expect(payload.totalSize, 1024);
      expect(payload.toJson().containsKey('requestId'), isFalse);
      expect(payload.toJson().containsKey('recipientUid'), isFalse);
    });

    test('missing optional strings fall back to friendly defaults', () {
      final payload =
          TransferRequestNotificationPayload.fromMap(const {'type': 'x'});

      expect(payload.senderName, 'Someone');
      expect(payload.filename, 'a file');
      expect(payload.requestId, isNull);
    });
  });

  group('TransferActivityNotificationPayload serialization', () {
    test('roundtrip preserves every field for each known kind', () {
      for (final kind in TransferActivityNotificationKind.values) {
        final payload = TransferActivityNotificationPayload(
          transferId: 't-$kind',
          fileName: 'video.mp4',
          isDownload: true,
          kind: kind,
          preferredTabIndex: 1,
          peerUserId: 'peer-1',
          peerDeviceId: 'peer-device-1',
        );
        final restored =
            TransferActivityNotificationPayload.fromMap(payload.toJson());

        expect(restored.transferId, 't-$kind');
        expect(restored.fileName, 'video.mp4');
        expect(restored.isDownload, isTrue);
        expect(restored.kind, kind);
        expect(restored.preferredTabIndex, 1);
        expect(restored.peerUserId, 'peer-1');
        expect(restored.peerDeviceId, 'peer-device-1');
      }
    });

    test('unknown kind on the wire falls back to progress', () {
      final payload = TransferActivityNotificationPayload.fromMap(
          {'kind': 'mystery-kind'});

      expect(payload.kind, TransferActivityNotificationKind.progress);
      expect(payload.isComplete, isFalse);
    });

    test('missing fields fall back to defaults', () {
      final payload =
          TransferActivityNotificationPayload.fromMap(const {});

      expect(payload.transferId, '');
      expect(payload.fileName, 'a file');
      expect(payload.isDownload, isFalse);
      expect(payload.kind, TransferActivityNotificationKind.progress);
    });

    test('resolvedTabIndex falls back based on completeness', () {
      int? tabIndex(String kind, [int? preferred]) =>
          TransferActivityNotificationPayload.fromMap({
            'kind': kind,
            if (preferred != null) 'preferredTabIndex': preferred,
          }).resolvedTabIndex;

      expect(tabIndex('complete'), 2);
      expect(tabIndex('started'), 0);
      expect(tabIndex('complete', 1), 1);
    });

    test('fromTransfer derives tab index from kind when omitted', () {
      final complete = TransferActivityNotificationPayload.fromTransfer(
        transferId: 't',
        fileName: 'f',
        isDownload: true,
        kind: TransferActivityNotificationKind.complete,
      );
      expect(complete.preferredTabIndex, 2);
    });

    test('legacy tabIndex key is honored when preferredTabIndex missing', () {
      final payload = TransferActivityNotificationPayload.fromMap(
          {'tabIndex': 2, 'preferredTabIndex': null});

      expect(payload.preferredTabIndex, 2);
    });

    test('preferredTabIndex accepts int, double, numeric string, else null',
        () {
      int? tabIndexOf(dynamic raw) => TransferActivityNotificationPayload.fromMap(
              {'preferredTabIndex': raw})
          .preferredTabIndex;

      expect(tabIndexOf(3), 3);
      expect(tabIndexOf(3.0), 3);
      expect(tabIndexOf('4'), 4);
      expect(tabIndexOf(null), isNull);
      expect(tabIndexOf('not-a-number'), isNull);
    });
  });

  group('TransferActivityNotificationKind mapping', () {
    test('wireValue matches name for every enum value', () {
      expect(TransferActivityNotificationKind.values.map((k) => k.wireValue),
          ['started', 'progress', 'complete']);
    });

    test('only complete opens history', () {
      for (final kind in TransferActivityNotificationKind.values) {
        expect(kind.opensHistory,
            kind == TransferActivityNotificationKind.complete);
      }
    });
  });

  group('NotificationPayload.tryParse', () {
    test('null yields null', () {
      expect(NotificationPayload.tryParse(null), isNull);
    });

    test('parses maps and json strings into typed payloads', () {
      final request = NotificationPayload.tryParse(<String, dynamic>{
        'type': 'transfer_request',
        'senderName': 'Ada'
      });
      final activity = NotificationPayload.tryParse(jsonEncode({
        'type': 'transfer_activity',
        'transferId': 't1',
        'fileName': 'f',
        'isDownload': true,
        'kind': 'complete',
      }));

      expect(request, isA<TransferRequestNotificationPayload>());
      expect(activity, isA<TransferActivityNotificationPayload>());
      expect((activity!
              as TransferActivityNotificationPayload)
          .isComplete, isTrue);
    });

    test('malformed json throws a typed parse exception, never crashes', () {
      expect(() => NotificationPayload.tryParse('{not valid json'),
          throwsA(isA<NotificationPayloadParseException>()));
    });

    test('json that decodes to a non-map throws a parse exception', () {
      expect(() => NotificationPayload.tryParse('[1, 2, 3]'),
          throwsA(isA<NotificationPayloadParseException>()));
      expect(() => NotificationPayload.tryParse('"just a string"'),
          throwsA(isA<NotificationPayloadParseException>()));
    });

    test('unsupported raw types throw a parse exception', () {
      expect(() => NotificationPayload.tryParse(42),
          throwsA(isA<NotificationPayloadParseException>()));
      expect(() => NotificationPayload.tryParse(true),
          throwsA(isA<NotificationPayloadParseException>()));
    });

    test('wrong-typed nested fields surface as parse exceptions', () {
      expect(
          () => NotificationPayload.tryParse(jsonEncode({
                'type': 'transfer_activity',
                'kind': 5,
              })),
          throwsA(isA<NotificationPayloadParseException>()));
    });
  });

  group('UnknownNotificationPayload', () {
    test('wraps unrecognized types and echoes raw data on toJson', () {
      final raw = {'type': 'future_kind', 'detail': 'x'};
      final payload = NotificationPayload.fromMap(raw);

      expect(payload, isA<UnknownNotificationPayload>());
      expect(payload.type, 'future_kind');
      expect(payload.toJson()['detail'], 'x');
      expect(payload.toJson()['type'], 'future_kind');
    });

    test('missing type key falls back to unknown type label', () {
      final payload = NotificationPayload.fromMap({'detail': 'y'});

      expect(payload.type, 'unknown');
      expect(payload.toJson(), {'detail': 'y'});
    });

    test('non-string type value fails the cast before dispatch', () {
      expect(
          () => NotificationPayload.tryParse(
              <String, dynamic>{'type': 7, 'detail': 'z'}),
          throwsA(isA<NotificationPayloadParseException>()));
    });

    test('toJson copies the raw map at call time', () {
      final raw = <String, dynamic>{'type': 'weird', 'n': 1};
      final payload = UnknownNotificationPayload(raw);

      final first = payload.toJson();
      raw['n'] = 2;

      expect(first['n'], 1);
      expect(first, isNot(same(raw)));
      expect(payload.toJson()['n'], 2);
    });
  });
}
