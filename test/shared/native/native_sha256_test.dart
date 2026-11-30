import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_incremental_digest_factory.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_incremental_digest_isolate.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/streaming_file_digest.dart';
import 'package:zap/shared/native/native_sha256.dart';

import '../../support/native_crypto_test_support.dart';

class _DigestSink implements Sink<Digest> {
  Digest? value;
  int closes = 0;

  @override
  void add(Digest data) => value = data;

  @override
  void close() => closes++;
}

void main() {
  const missing = 'definitely/missing/zap_crypto.bin';
  final random = Random(7);
  final payload = Uint8List.fromList(
      List<int>.generate(3 * 1024 * 1024 + 17, (_) => random.nextInt(256)));
  final expected = sha256.convert(payload).toString();

  List<Uint8List> chunksOf(Uint8List bytes, int size) => <Uint8List>[
        for (var i = 0; i < bytes.length; i += size)
          Uint8List.sublistView(
              bytes, i, i + size < bytes.length ? i + size : bytes.length),
      ];

  test('falls back to package:crypto when the library is missing', () {
    expect(NativeSha256.tryCreate(libraryPath: missing), isNull);
    final sink = _DigestSink();
    startSha256Conversion(sink, allowNative: true, libraryPath: missing)
      ..add(payload)
      ..close();
    expect(sink.value.toString(), expected);
    expect(
      createWebRTCIncrementalDigest(nativeLibraryPath: missing),
      isA<WebRTCIsolateIncrementalDigest>(),
    );
    final digest = StreamingFileDigest(nativeLibraryPath: missing);
    expect(digest.usesNative, isFalse);
    digest.dispose();
  });

  group('with the native library', () {
    final lib = nativeCryptoLibraryPath();

    test('matches known vectors, including empty input', () {
      expect(NativeSha256.tryCreate(libraryPath: lib)!.close().toString(),
          sha256.convert(const <int>[]).toString());
      final abc = NativeSha256.tryCreate(libraryPath: lib)!
        ..add(utf8.encode('abc'));
      expect(abc.close().toString(),
          'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    });

    test('matches package:crypto across uneven chunks and slices', () {
      final sink = _DigestSink();
      final input = startSha256Conversion(sink, allowNative: true, libraryPath: lib);
      var offset = 0;
      for (final size in <int>[1, 63, 64, 65, 4096, 1 << 20]) {
        input.addSlice(payload, offset, offset + size, false);
        offset += size;
      }
      input.add(payload.sublist(offset)); // a plain List<int> path
      input.close();
      expect(sink.value.toString(), expected);
      expect(sink.closes, 1);
    });

    test('rejects use after close', () {
      final native = NativeSha256.tryCreate(libraryPath: lib)!..close();
      expect(() => native.add(<int>[1]), throwsStateError);
      expect(native.close, throwsStateError);
      native.dispose(); // still safe
    });

    test('WebRTC incremental digest hashes inline and matches', () async {
      final digest = createWebRTCIncrementalDigest(nativeLibraryPath: lib);
      expect(digest, isA<WebRTCNativeIncrementalDigest>());
      for (final chunk in chunksOf(payload, 256 * 1024)) {
        digest.add(chunk);
      }
      expect(await digest.finish(), expected);
      expect(await digest.finish(), isNull); // finished digests do not repeat
    });

    test('WebRTC incremental digest reports null after dispose', () async {
      final digest = createWebRTCIncrementalDigest(nativeLibraryPath: lib)
        ..add(payload)
        ..dispose();
      expect(await digest.finish(), isNull);
    });

    test('StreamingFileDigest uses native and matches the Dart digest',
        () async {
      final native = StreamingFileDigest(nativeLibraryPath: lib);
      final dart = StreamingFileDigest(allowNative: false);
      expect(native.usesNative, isTrue);
      expect(dart.usesNative, isFalse);
      for (final chunk in chunksOf(payload, 64 * 1024)) {
        await native.add(chunk);
        await dart.add(chunk);
      }
      expect(await native.finish(), expected);
      expect(await dart.finish(), expected);
      await expectLater(native.add(Uint8List(1)), throwsStateError);
    });
  }, skip: nativeCryptoSkipReason());
}
