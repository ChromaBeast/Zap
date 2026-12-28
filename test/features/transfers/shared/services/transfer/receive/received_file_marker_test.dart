import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/received_file_marker.dart';

void main() {
  test('Windows mark is an internet-zone stream beside the file', () {
    expect(ReceivedFileMarker.windowsZoneStreamPath(r'C:\Zap\a.docx'),
        r'C:\Zap\a.docx:Zone.Identifier');
    expect(ReceivedFileMarker.windowsZoneContent, contains('ZoneId=3'));
  });

  test('macOS mark carries the time in hex seconds', () {
    expect(
      ReceivedFileMarker.macQuarantineValue(
          DateTime.fromMillisecondsSinceEpoch(0x10 * 1000)),
      '0081;10;Zap;',
    );
  });

  test('marking a missing file never throws', () async {
    await ReceivedFileMarker.mark('/nonexistent/zap/file.txt');
  });
}
