import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zap/shared/utils/transfer_string_utils.dart';

void main() {
  group('sanitizeFilename', () {
    test('keeps letters from any script', () {
      expect(TransferStringUtils.sanitizeFilename('résumé.pdf'), 'résumé.pdf');
      expect(TransferStringUtils.sanitizeFilename('照片.jpg'), '照片.jpg');
      expect(TransferStringUtils.sanitizeFilename('नमस्ते.txt'), 'नमस्ते.txt');
      expect(TransferStringUtils.sanitizeFilename('a..b.txt'), 'a..b.txt');
      expect(TransferStringUtils.sanitizeFilename('.gitkeep'), '.gitkeep');
    });

    test('replaces separators, reserved and control characters', () {
      expect(TransferStringUtils.sanitizeFilename('a/b\\c.txt'), 'a_b_c.txt');
      expect(TransferStringUtils.sanitizeFilename('q?<x>:"|*.txt'),
          'q__x_____.txt');
      expect(TransferStringUtils.sanitizeFilename('bell\x07.txt'), 'bell_.txt');
    });

    test('never returns a traversal or empty name', () {
      for (final name in ['.', '..', '...', '  ', '']) {
        final sanitized = TransferStringUtils.sanitizeFilename(name);
        expect(sanitized, startsWith('unnamed_file_'));
      }
      expect(TransferStringUtils.sanitizeFilename('report. '), 'report');
    });

    test('defuses Windows device names', () {
      expect(TransferStringUtils.sanitizeFilename('CON'), '_CON');
      expect(TransferStringUtils.sanitizeFilename('nul.txt'), '_nul.txt');
      expect(TransferStringUtils.sanitizeFilename('console.txt'), 'console.txt');
    });
  });

  group('sanitizeRelativePath', () {
    test('drops traversal segments instead of renaming them', () {
      final path = TransferStringUtils.sanitizeRelativePath(
        '../../Reports/summary.txt',
        fallbackFileName: 'fallback.txt',
      );
      expect(p.split(path), ['Reports', 'summary.txt']);
    });

    test('splits Windows separators into folders', () {
      final path = TransferStringUtils.sanitizeRelativePath(
        r'Фото\..\отпуск\a.jpg',
        fallbackFileName: 'fallback.txt',
      );
      expect(p.split(path), ['Фото', 'отпуск', 'a.jpg']);
    });

    test('falls back when nothing safe remains', () {
      expect(
        TransferStringUtils.sanitizeRelativePath('../..',
            fallbackFileName: 'fallback.txt'),
        'fallback.txt',
      );
    });
  });
}
