import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/received_file_marker.dart';

void main() {
  test('Windows mark is an internet-zone stream beside the file', () {
    expect(ReceivedFileMarker.windowsZoneStreamPath(r'C:\Zap\a.docx'),
        r'C:\Zap\a.docx:Zone.Identifier');
    expect(ReceivedFileMarker.windowsZoneContent,
        '[ZoneTransfer]\r\nZoneId=3\r\n');
  });

  test('macOS mark carries the time in hex seconds', () {
    expect(
      ReceivedFileMarker.macQuarantineValue(
          DateTime.fromMillisecondsSinceEpoch(0x10 * 1000)),
      '0081;10;Zap;',
    );
  });

  test('on Windows the zone is written to the stream', () async {
    final dir = await Directory.systemTemp.createTemp('zap_marker');
    addTearDown(() => dir.delete(recursive: true));
    final path = '${dir.path}${Platform.pathSeparator}a.docx';
    await File(path).writeAsString('x');
    expect(await ReceivedFileMarker.mark(path, operatingSystem: 'windows'),
        isTrue);
    // Elsewhere than on Windows this is simply a file with that name.
    if (!Platform.isWindows) {
      expect(await File('$path:Zone.Identifier').readAsString(),
          ReceivedFileMarker.windowsZoneContent);
    }
    expect(await File(path).readAsString(), 'x');
  });

  test('on macOS xattr sets quarantine, and its failure is reported', () async {
    final calls = <List<String>>[];
    Future<bool> mark(int exitCode) => ReceivedFileMarker.mark(
          '/Zap/a.pdf',
          operatingSystem: 'macos',
          run: (executable, arguments) async {
            calls.add([executable, ...arguments]);
            return ProcessResult(1, exitCode, '', '');
          },
        );
    expect(await mark(0), isTrue);
    expect(calls.single, [
      '/usr/bin/xattr',
      '-w',
      'com.apple.quarantine',
      startsWith('0081;'),
      '/Zap/a.pdf',
    ]);
    expect(await mark(1), isFalse);
  });

  test('a mark that cannot be written is reported, never thrown', () async {
    expect(
        await ReceivedFileMarker.mark('/nonexistent/zap/file.txt',
            operatingSystem: 'windows'),
        isFalse);
    expect(
        await ReceivedFileMarker.mark('/nonexistent/zap/file.txt',
            operatingSystem: 'linux'),
        isTrue);
  });
}
