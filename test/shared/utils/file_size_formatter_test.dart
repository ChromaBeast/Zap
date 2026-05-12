import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

void main() {
  group('FileSizeFormatter', () {
    test('formats zero and negative bytes', () {
      expect(FileSizeFormatter.format(0), '0 B');
      expect(FileSizeFormatter.format(-1), '0 B');
    });

    test('formats bytes', () {
      expect(FileSizeFormatter.format(1), '1 B');
      expect(FileSizeFormatter.format(512), '512 B');
      expect(FileSizeFormatter.format(1023), '1023 B');
    });

    test('formats kilobytes', () {
      expect(FileSizeFormatter.format(1024), '1 KB');
      expect(FileSizeFormatter.format(1536), '1.5 KB');
      expect(FileSizeFormatter.format(10240), '10 KB');
    });

    test('formats megabytes', () {
      expect(FileSizeFormatter.format(1048576), '1 MB');
      expect(FileSizeFormatter.format(1572864), '1.5 MB');
      expect(FileSizeFormatter.format(10485760), '10 MB');
    });

    test('formats gigabytes', () {
      expect(FileSizeFormatter.format(1073741824), '1 GB');
      expect(FileSizeFormatter.format(10737418240), '10 GB');
    });

    test('formats terabytes', () {
      expect(FileSizeFormatter.format(1099511627776), '1 TB');
    });
  });
}
