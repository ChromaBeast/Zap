import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/sender_label.dart';

import '../../../../../../shared/get_storage_test_support.dart';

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
        'update.msu',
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

  group('AutoAcceptLedger', () {
    test('many small offers add up to the same limits as one big one', () {
      var now = DateTime(2026);
      final ledger = AutoAcceptLedger(clock: () => now);
      const half = AutoAcceptGuard.maxAutoAcceptBytes ~/ 2;
      expect(
          ledger.tryReserve('a', fileCount: 1, totalBytes: half), isNotNull);
      expect(
          ledger.tryReserve('a', fileCount: 1, totalBytes: half), isNotNull);
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: 1), isNull);
      // Another sender has an allowance of their own.
      expect(ledger.tryReserve('b', fileCount: 1, totalBytes: 1), isNotNull);
      now = now.add(AutoAcceptLedger.window);
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: 1), isNotNull);
    });

    test('an offer that was not accepted is not counted', () {
      final ledger = AutoAcceptLedger();
      const all = AutoAcceptGuard.maxAutoAcceptBytes;
      final first = ledger.tryReserve('a', fileCount: 1, totalBytes: all);
      ledger.release(first!);
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: all), isNotNull);
      // Already taken back.
      ledger.release(first);
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: 1), isNull);
    });

    test('of two equal offers only the one not accepted is taken back', () {
      var now = DateTime(2026);
      final ledger = AutoAcceptLedger(clock: () => now);
      const half = AutoAcceptGuard.maxAutoAcceptBytes ~/ 2;
      final older = ledger.tryReserve('a', fileCount: 1, totalBytes: half);
      now = now.add(const Duration(minutes: 30));
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: half), isNotNull);
      ledger.release(older!);
      // The newer one still counts after the older would have expired.
      now = now.add(const Duration(minutes: 40));
      expect(
          ledger.tryReserve('a',
              fileCount: 1, totalBytes: AutoAcceptGuard.maxAutoAcceptBytes),
          isNull);
    });

    test('a restart does not start a new hour', () async {
      final storage = await initTestStorage('auto_accept_ledger');
      var now = DateTime(2026);
      AutoAcceptLedger open() =>
          AutoAcceptLedger(storage: storage, clock: () => now);
      const all = AutoAcceptGuard.maxAutoAcceptBytes;
      expect(open().tryReserve('a', fileCount: 1, totalBytes: all), isNotNull);
      expect(open().tryReserve('a', fileCount: 1, totalBytes: 1), isNull);
      now = now.add(AutoAcceptLedger.window);
      expect(open().tryReserve('a', fileCount: 1, totalBytes: 1), isNotNull);
    });

    test('the file count is limited too', () {
      final ledger = AutoAcceptLedger();
      for (var i = 0; i < AutoAcceptGuard.maxAutoAcceptFiles; i++) {
        expect(ledger.tryReserve('a', fileCount: 1, totalBytes: 1), isNotNull);
      }
      expect(ledger.tryReserve('a', fileCount: 1, totalBytes: 1), isNull);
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
