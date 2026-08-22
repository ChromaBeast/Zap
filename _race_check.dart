// TEMPORARY verification harness for the isolate dispose/spawn race fixes.
// Delete after running.
//
// Process exit is NOT a valid leak signal: the Dart VM tears down spawned
// isolates when the main isolate returns. So this asks the VM service directly
// how many worker isolates are still alive after the races.
//
// Run with: dart run --enable-vm-service=0 _race_check.dart
import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';

import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_incremental_digest_isolate.dart';

const _workerNames = <String>{'webrtc-chunk-cipher', 'webrtc-incoming-digest'};

Future<List<String>> liveWorkerIsolates() async {
  final info = await developer.Service.getInfo();
  final server = info.serverUri;
  if (server == null) {
    throw StateError('VM service not enabled; rerun with --enable-vm-service=0');
  }
  final client = HttpClient();
  try {
    final response = await (await client.getUrl(server.resolve('getVM'))).close();
    final decoded =
        jsonDecode(await response.transform(utf8.decoder).join()) as Map<String, dynamic>;
    final isolates =
        (decoded['result'] as Map<String, dynamic>)['isolates'] as List<dynamic>;
    return isolates
        .map((e) => (e as Map<String, dynamic>)['name']?.toString() ?? '?')
        .where(_workerNames.contains)
        .toList();
  } finally {
    client.close();
  }
}

Future<void> main() async {
  final unhandled = <Object>[];

  await runZonedGuarded(() async {
    final keyBytes = Uint8List(32);
    Uint8List plain() => Uint8List(64);

    // Race 1: dispose() runs while Isolate.spawn is still pending.
    final racedPool = WebRTCChunkCipherPool(keyBytes: keyBytes, workerCount: 4);
    final racedSubmit = racedPool.encryptFrame(
      plainChunk: plain(),
      nonce: Uint8List(12),
      aad: Uint8List(0),
    );
    racedPool.dispose();
    try {
      await racedSubmit;
      print('FAIL: in-flight submit completed after dispose');
    } catch (e) {
      print('ok: in-flight submit rejected with ${e.runtimeType}');
    }

    // Race 2: the digest is disposed while its spawn is pending.
    final racedDigest = WebRTCIsolateIncrementalDigest();
    racedDigest.add(Uint8List(64));
    racedDigest.dispose();
    print('ok: digest after race returned ${await racedDigest.finish()}');

    // Normal paths must still work, and must still release their isolates.
    final livePool = WebRTCChunkCipherPool(keyBytes: keyBytes, workerCount: 2);
    final frame = await livePool.encryptFrame(
      plainChunk: plain(),
      nonce: Uint8List(12),
      aad: Uint8List(0),
    );
    final roundTrip = await livePool.decryptFrame(
      frame: frame,
      nonce: Uint8List(12),
      aad: Uint8List(0),
    );
    print('ok: live pool round-tripped ${roundTrip.length} bytes '
        'via ${frame.length}-byte frame');
    livePool.dispose();

    final liveDigest = WebRTCIsolateIncrementalDigest();
    liveDigest.add(Uint8List.fromList(List<int>.filled(1024, 7)));
    print('ok: live digest returned ${await liveDigest.finish()}');
  }, (Object error, StackTrace stack) {
    unhandled.add(error);
    print('UNHANDLED: $error');
  });

  // Let the kills and any late unhandled async error settle.
  await Future<void>.delayed(const Duration(seconds: 3));
  final leaked = await liveWorkerIsolates();
  print('unhandled async errors: ${unhandled.length}');
  print('LEAKED WORKER ISOLATES: ${leaked.length} $leaked');
}
