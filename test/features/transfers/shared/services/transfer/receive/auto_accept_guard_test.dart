import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';

void main() {
  group('AutoAcceptGuard', () {
    test('flags risky extensions case-insensitively, including double ones',
        () {
      for (final name in [
        'a.apk',
        'B.EXE',
        'x.xapk',
        'run.sh',
        'photo.jpg.exe',
        'a.exe. ',
        'dir\\evil.ps1',
        'dir/inst.msi',
        'Z.Jar',
        'x.dll',
        'x.lnk',
        'setup.msixbundle',
        'tool.msc',
        'disk.iso',
        'link.url',
        'x.settingcontent-ms',
      ]) {
        expect(AutoAcceptGuard.isRiskyFileName(name), isTrue, reason: name);
      }
    });

    test('allows ordinary files', () {
      for (final name in ['photo.jpg', 'doc.pdf', 'exe', 'archive.zip', 'a.']) {
        expect(AutoAcceptGuard.isRiskyFileName(name), isFalse, reason: name);
      }
    });

    test('enforces size and count caps', () {
      expect(
        AutoAcceptGuard.canAutoAccept(
            fileNames: ['a.jpg'],
            totalBytes: AutoAcceptGuard.maxAutoAcceptBytes),
        isTrue,
      );
      expect(
        AutoAcceptGuard.canAutoAccept(
            fileNames: ['a.jpg'],
            totalBytes: AutoAcceptGuard.maxAutoAcceptBytes + 1),
        isFalse,
      );
      expect(
        AutoAcceptGuard.canAutoAccept(
          fileNames: List.generate(
              AutoAcceptGuard.maxAutoAcceptFiles, (i) => '$i.txt'),
          totalBytes: 10,
        ),
        isTrue,
      );
      expect(
        AutoAcceptGuard.canAutoAccept(
          fileNames: List.generate(
              AutoAcceptGuard.maxAutoAcceptFiles + 1, (i) => '$i.txt'),
          totalBytes: 10,
        ),
        isFalse,
      );
    });

    test('one risky file blocks the whole offer', () {
      expect(
        AutoAcceptGuard.canAutoAccept(
            fileNames: ['a.jpg', 'setup.exe'], totalBytes: 10),
        isFalse,
      );
    });
  });

  group('sanitizeSenderLabel', () {
    test('strips bidi/control chars, collapses whitespace, caps length', () {
      expect(sanitizeSenderLabel('  A\u202Eli\u200Bce \n\t Smith  '),
          'A li ce Smith');
      final long = sanitizeSenderLabel('x' * 100);
      expect(long.runes.length, 41);
      expect(long.endsWith('…'), isTrue);
    });

    test('appends a short sender id suffix', () {
      expect(sanitizeSenderLabel('Alice', senderId: 'abcdef123'),
          'Alice (#abcde)');
      expect(sanitizeSenderLabel('Alice', senderId: ' '), 'Alice');
    });

    test('falls back when nothing usable remains', () {
      expect(sanitizeSenderLabel('\u202E', fallback: 'Someone'), 'Someone');
      expect(sanitizeSenderLabel(null, senderId: 'ab'), '#ab');
    });
  });
}
