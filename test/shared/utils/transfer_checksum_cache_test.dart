import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/transfer_checksum_cache.dart';

void main() {
  test('shares in-flight work and retains its completed result', () async {
    final cache = TransferChecksumCache(capacity: 2);
    final gate = Completer<String?>();
    var calls = 0;
    Future<String?> compute() {
      calls++;
      return gate.future;
    }

    final first = cache.getOrCompute('file', compute);
    final second = cache.getOrCompute('file', compute);
    expect(identical(first, second), isTrue);
    expect(calls, 1);
    gate.complete('digest');
    expect(await first, 'digest');
    expect(await cache.getOrCompute('file', compute), 'digest');
    expect(calls, 1);
  });

  test('evicts failures and oldest completed values', () async {
    final cache = TransferChecksumCache(capacity: 1);
    await expectLater(
      cache.getOrCompute('bad', () async => throw StateError('bad')),
      throwsStateError,
    );
    expect(await cache.getOrCompute('bad', () async => 'recovered'),
        'recovered');
    expect(await cache.getOrCompute('next', () async => 'next'), 'next');
    expect(await cache.getOrCompute('bad', () async => 'recomputed'),
        'recomputed');
  });
}
