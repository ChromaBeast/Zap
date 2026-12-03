import 'dart:async';
import 'dart:io' show ZLibDecoder;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_gzip_worker.dart';

Stream<List<int>> _chunks(int count, int size) async* {
  for (var i = 0; i < count; i++) {
    yield Uint8List.fromList(List<int>.generate(
        size, (j) => 'zap text line $i/$j\n'.codeUnitAt(j % 12)));
  }
}

void main() {
  test('round-trips through gzip on the worker', () async {
    final original = <int>[];
    await for (final c in _chunks(40, 64 * 1024)) {
      original.addAll(c);
    }
    final compressed = <int>[];
    await for (final c in gzipOnWorker(_chunks(40, 64 * 1024))) {
      compressed.addAll(c);
    }
    expect(compressed.length, lessThan(original.length));
    expect(ZLibDecoder(gzip: true).convert(compressed), original);
  });

  test('an empty source yields a valid empty gzip stream', () async {
    final compressed = <int>[];
    await for (final c in gzipOnWorker(const Stream<List<int>>.empty())) {
      compressed.addAll(c);
    }
    expect(ZLibDecoder(gzip: true).convert(compressed), isEmpty);
  });

  test('a source error reaches the listener', () async {
    final source = StreamController<List<int>>();
    final result = gzipOnWorker(source.stream).toList();
    source.add([1, 2, 3]);
    source.addError(StateError('read failed'));
    await expectLater(result, throwsA(isA<StateError>()));
    await source.close();
  });

  test('cancelling stops reading the source', () async {
    var cancelled = false;
    final source =
        StreamController<List<int>>(onCancel: () => cancelled = true);
    final sub = gzipOnWorker(source.stream).listen((_) {});
    source.add(Uint8List(1024));
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await sub.cancel();
    expect(cancelled, isTrue);
  });
}
