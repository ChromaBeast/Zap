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
        expect(TransferStringUtils.sanitizeFilename(name), 'unnamed_file');
      }
      expect(TransferStringUtils.sanitizeFilename('report. '), 'report');
    });

    test('folders are compared the way they are saved', () {
      expect(TransferStringUtils.sameFolder(null, 'a.txt'), isTrue);
      expect(TransferStringUtils.sameFolder(r'trip\a.txt', 'trip/a.txt'),
          isTrue);
      expect(TransferStringUtils.sameFolder('trip/a.txt', 'work/a.txt'),
          isFalse);
      expect(TransferStringUtils.sameFolder('trip/a.txt', null), isFalse);
    });

    test('defuses Windows device names', () {
      expect(TransferStringUtils.sanitizeFilename('CON'), '_CON');
      expect(TransferStringUtils.sanitizeFilename('nul.txt'), '_nul.txt');
      expect(TransferStringUtils.sanitizeFilename('console.txt'), 'console.txt');
    });

    test('replaces invisible and text-direction characters', () {
      expect(TransferStringUtils.sanitizeFilename('invoice\u202Efdp.exe'),
          'invoice_fdp.exe');
      expect(TransferStringUtils.sanitizeFilename('a.ex\u200Be'), 'a.ex_e');
      // Joiners are part of some scripts and of family emoji.
      expect(TransferStringUtils.sanitizeFilename('क्\u200Dष.txt'),
          'क्\u200Dष.txt');
    });
  });

  group('sanitizeRelativePath', () {
    test('drops traversal segments instead of renaming them', () {
      final path = TransferStringUtils.sanitizeRelativePath(
        '../../Reports/summary.txt',
        fileName: 'summary.txt',
      );
      expect(p.split(path), ['Reports', 'summary.txt']);
    });

    test('splits Windows separators into folders', () {
      final path = TransferStringUtils.sanitizeRelativePath(
        r'Фото\..\отпуск\a.jpg',
        fileName: 'a.jpg',
      );
      expect(p.split(path), ['Фото', 'отпуск', 'a.jpg']);
    });

    test('is just the file name when no folder remains', () {
      for (final relative in [null, '', '../..', 'photo.jpg']) {
        expect(
          TransferStringUtils.sanitizeRelativePath(relative,
              fileName: 'photo.jpg'),
          'photo.jpg',
        );
      }
    });

    test('never saves under the last segment the sender put in the path', () {
      expect(
        TransferStringUtils.sanitizeRelativePath('setup.exe',
            fileName: 'photo.jpg'),
        'photo.jpg',
      );
      expect(
        p.split(TransferStringUtils.sanitizeRelativePath(r'Trip\run.bat',
            fileName: 'photo.jpg')),
        ['Trip', 'photo.jpg'],
      );
    });
  });
}
