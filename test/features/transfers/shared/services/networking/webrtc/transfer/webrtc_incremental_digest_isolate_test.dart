import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_incremental_digest_isolate.dart';

void main() {
  test('queued chunks are hashed in order and finishing is idempotent',
      () async {
    final digest = WebRTCIsolateIncrementalDigest();
    addTearDown(digest.dispose);
    digest.add(Uint8List.fromList([1, 2]));
    digest.add(Uint8List.fromList([3, 4, 5]));
    final result = digest.finish();
    digest.add(Uint8List.fromList([6]));
    expect(await result, sha256.convert([1, 2, 3, 4, 5]).toString());
  });

  test('empty transfer has the standard empty SHA-256', () async {
    final digest = WebRTCIsolateIncrementalDigest();
    addTearDown(digest.dispose);
    expect(await digest.finish(), sha256.convert([]).toString());
  });

  test('exceeding queue window falls back to disk verification', () async {
    final digest = WebRTCIsolateIncrementalDigest(maxOutstandingBytes: 2);
    addTearDown(digest.dispose);
    digest.add(Uint8List.fromList([1, 2, 3]));
    expect(await digest.finish(), isNull);
    digest.add(Uint8List(1));
    expect(await digest.finish(), isNull);
  });

  test('disposing during worker startup completes without leaking a wait',
      () async {
    final digest = WebRTCIsolateIncrementalDigest();
    digest.dispose();
    digest.dispose();
    expect(await digest.finish(), isNull);
  });
}
