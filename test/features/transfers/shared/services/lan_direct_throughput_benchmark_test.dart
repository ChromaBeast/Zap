@Timeout(Duration(minutes: 15))
@Skip('Manual benchmark, not a correctness test; run with '
    '--run-skipped: see the doc comment below')
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

import 'lan_loopback_harness.dart';

/// Baseline numbers for the LAN Direct route over a real loopback socket: one
/// large file (throughput and time to first byte) and many small files
/// (per-file overhead). Loopback removes Wi-Fi from the picture, so this
/// measures what the app itself costs — hashing, copies, per-file round trips —
/// and must be read next to a two-device run.
///
/// Sizes can be overridden with ZAP_BENCH_LARGE_MB, ZAP_BENCH_SMALL_COUNT and
/// ZAP_BENCH_SMALL_KB.
///
/// Run with:
///   flutter test test/features/transfers/shared/services/lan_direct_throughput_benchmark_test.dart --run-skipped -r expanded
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LanLoopback lan;

  int env(String name, int fallback) =>
      int.tryParse(Platform.environment[name] ?? '') ?? fallback;

  final largeMb = env('ZAP_BENCH_LARGE_MB', 1024);
  final smallCount = env('ZAP_BENCH_SMALL_COUNT', 2000);
  final smallKb = env('ZAP_BENCH_SMALL_KB', 50);

  setUp(() async => lan = await LanLoopback.start());
  tearDown(() async => lan.dispose());

  String rate(int bytes, Duration elapsed) {
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds <= 0) return 'n/a';
    return '${(bytes / (1024 * 1024) / seconds).toStringAsFixed(1)} MB/s';
  }

  Future<ShareableFile> writeFile(String name, int size, Random random) async {
    final file = File('${lan.directory.path}/outbox/$name');
    await file.create(recursive: true);
    final block = Uint8List.fromList(
      List<int>.generate(min(size, 1024 * 1024), (_) => random.nextInt(256)),
    );
    final out = await file.open(mode: FileMode.write);
    try {
      var written = 0;
      while (written < size) {
        final take = min(block.length, size - written);
        await out.writeFrom(block, 0, take);
        written += take;
      }
    } finally {
      await out.close();
    }
    return ShareableFile(name: name, size: size, path: file.path);
  }

  /// Time until the receiver has saved its first bytes of any transfer.
  Future<Duration> firstByte(Stopwatch watch) async {
    while (true) {
      if (lan.receiver.activeTransfers.any((t) => t.progress > 0)) {
        return watch.elapsed;
      }
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  test('one large file', () async {
    final size = largeMb * 1024 * 1024;
    final file = await writeFile('large.bin', size, Random(1));

    // Sent first, with a cold checksum cache, so a sender that pre-hashes pays
    // for it here exactly as it would on a freshly picked file.
    final watch = Stopwatch()..start();
    final first = firstByte(watch);
    final sent = await lan.sender.sendFilesToDevice(lan.target, [file]);
    final total = watch.elapsed;

    final hashWatch = Stopwatch()..start();
    await TransferChecksum.sha256ForFilePath(file.path!, fileSize: size,
        useIsolate: false);
    final hashElapsed = hashWatch.elapsed;

    expect(sent, isTrue);
    expect(await File('${lan.inbox}/large.bin').length(), size);
    // ignore: avoid_print
    print('LAN large file: $largeMb MB in ${total.inMilliseconds} ms = '
        '${rate(size, total)}; first byte after '
        '${(await first).inMilliseconds} ms; reference SHA-256 pass '
        '${hashElapsed.inMilliseconds} ms = ${rate(size, hashElapsed)}');
  });

  test('several large files', () async {
    const count = 3;
    final size = largeMb ~/ count * 1024 * 1024;
    final files = [
      for (var i = 0; i < count; i++)
        await writeFile('multi$i.bin', size, Random(10 + i)),
    ];

    final watch = Stopwatch()..start();
    final sent = await lan.sender.sendFilesToDevice(lan.target, files);
    final total = watch.elapsed;

    expect(sent, isTrue);
    // ignore: avoid_print
    print('LAN large files: $count x ${size ~/ (1024 * 1024)} MB in '
        '${total.inMilliseconds} ms = ${rate(size * count, total)}');
  });

  test('many small files', () async {
    final size = smallKb * 1024;
    final random = Random(2);
    final files = <ShareableFile>[
      for (var i = 0; i < smallCount; i++)
        await writeFile('small/f$i.bin', size, random),
    ];

    final watch = Stopwatch()..start();
    final sent = await lan.sender.sendFilesToDevice(lan.target, files);
    final total = watch.elapsed;

    expect(sent, isTrue);
    final bytes = size * smallCount;
    // ignore: avoid_print
    print('LAN small files: $smallCount x $smallKb KB in '
        '${total.inMilliseconds} ms = ${rate(bytes, total)}, '
        '${(total.inMicroseconds / smallCount / 1000).toStringAsFixed(2)} '
        'ms per file');
  });
}
