import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/macos_quarantine.dart';

void main() {
  test('the mark holds the download flag, time and app name', () {
    final time = DateTime.fromMillisecondsSinceEpoch(0x65a00000 * 1000);
    expect(macosQuarantineValue(time), '0081;65a00000;Zap;');
  });

  test('macOS marks the file and other platforms run nothing', () async {
    final calls = <List<String>>[];
    Future<ProcessResult> run(String executable, List<String> args) async {
      calls.add([executable, ...args]);
      return ProcessResult(1, 1, '', 'xattr: failed');
    }

    await quarantineReceivedFile('/tmp/app.dmg', isMacOS: false, run: run);
    expect(calls, isEmpty);

    // A disk that cannot store the mark does not fail the transfer.
    await quarantineReceivedFile('/tmp/app.dmg', isMacOS: true, run: run);
    expect(calls.single, [
      '/usr/bin/xattr',
      '-w',
      'com.apple.quarantine',
      matches(RegExp(r'^0081;[0-9a-f]+;Zap;$')),
      '/tmp/app.dmg',
    ]);
  });

  test('a missing xattr does not fail the transfer', () async {
    await quarantineReceivedFile('/tmp/app.dmg',
        isMacOS: true,
        run: (executable, args) =>
            throw ProcessException(executable, args, 'missing', 2));
  });

  test('a received file is marked on macOS and readable everywhere', () async {
    final dir = await Directory.systemTemp.createTemp('zap_quarantine');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.dmg')..writeAsStringSync('data');

    await quarantineReceivedFile(file.path);

    expect(file.readAsStringSync(), 'data');
    if (Platform.isMacOS) {
      final mark = await Process.run(
          '/usr/bin/xattr', ['-p', 'com.apple.quarantine', file.path]);
      expect(mark.stdout, contains(';Zap;'));
    }
  });
}
