import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';

void main() {
  test('relative paths neutralize traversal and retain safe nested names', () {
    final path = TransportTransferSupport.buildSafeRelativePath(
      fileName: 'summary.txt',
      relativePath: '../../Reports/summary.txt',
    );
    final segments = p.split(path);
    expect(segments, isNot(contains('..')));
    expect(segments.skip(segments.length - 2), ['Reports', 'summary.txt']);

    final fallback = TransportTransferSupport.buildSafeRelativePath(
      fileName: 'fallback.txt',
      relativePath: '../..',
    );
    expect(p.split(fallback), isNot(contains('..')));
  });

  test('available path keeps existing file and chooses next free name',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap_paths_');
    addTearDown(() => directory.delete(recursive: true));
    final base = p.join(directory.path, 'report.txt');
    await File(base).writeAsString('original');
    await File(p.join(directory.path, 'report (1).txt')).writeAsString('copy');

    final available = await TransportTransferSupport.resolveAvailablePath(base);

    expect(available, p.join(directory.path, 'report (2).txt'));
    expect(await File(base).readAsString(), 'original');
  });

  test('files saved at the same moment never claim the same path', () async {
    final directory = await Directory.systemTemp.createTemp('zap_claims_');
    addTearDown(() => directory.delete(recursive: true));
    final base = p.join(directory.path, 'new', 'report.txt');

    final claimed = await Future.wait([
      for (var i = 0; i < 5; i++)
        TransportTransferSupport.claimAvailablePath(base),
    ]);

    expect(claimed.toSet(), hasLength(5));
    expect(await TransportTransferSupport.claimFile(File(base)), isFalse);
  });
}
