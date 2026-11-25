import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/shareable_file.dart';
import '../test_platform_file.dart';

void main() {
  test(
      'directory selection preserves relative folders, ignores links, sorts paths',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap_directory');
    addTearDown(() => directory.delete(recursive: true));
    await Directory('${directory.path}/nested').create();
    await File('${directory.path}/Z.txt').writeAsString('last');
    await File('${directory.path}/a.txt').writeAsString('first');
    await File('${directory.path}/nested/data.json').writeAsString('{}');
    await Link('${directory.path}/ignored-link')
        .create('${directory.path}/a.txt');
    final files = await ShareableFile.fromDirectory(directory.path);
    expect(files.map((f) => f.displayPath),
        ['a.txt', 'nested/data.json', 'Z.txt']);
    expect(files.map((f) => f.size), [5, 2, 4]);
    expect(files.every((f) => f.cameFromDirectory), isTrue);
    expect(files.every((f) => f.sourceRoot == directory.path), isTrue);
    expect(files.map(shareableFileSelectionKey).toSet(), hasLength(3));
    final nested = files[1];
    final renamed = nested.copyWith(name: 'renamed.json', size: 10);
    expect(renamed.name, 'renamed.json');
    expect(renamed.size, 10);
    expect(renamed.path, nested.path);
    expect(renamed.displayPath, 'nested/data.json');
    expect(
        await ShareableFile.fromDirectory('${directory.path}/absent'), isEmpty);
  });

  test('platform files retain byte length and original handles', () async {
    final source = TestPlatformFile(
        name: 'note.txt',
        size: 5,
        bytes: Uint8List.fromList('hello'.codeUnits));
    final items = await ShareableFile.fromPlatformFiles([source]);
    expect(items.single.size, 5);
    expect(items.single.file, same(source));
    expect(items.single.fileName, 'note.txt');
    expect(items.single.displayPath, 'note.txt');
    expect(items.single.cameFromDirectory, isFalse);
    expect(await items.single.openRead(2).expand((chunk) => chunk).toList(),
        'llo'.codeUnits);
    expect(shareableFileSelectionKey(items.single), isNotEmpty);
    final changed =
        items.single.copyWith(relativePath: '', sourceRoot: '/root');
    expect(changed.normalizedRelativePath, 'note.txt');
  });

  test('unreadable subfolders are skipped and reported by their own path',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap_unreadable');
    final locked = Directory('${directory.path}/locked');
    await locked.create();
    await File('${locked.path}/secret.txt').writeAsString('secret');
    await File('${directory.path}/open.txt').writeAsString('open');
    await Process.run('chmod', ['000', locked.path]);
    addTearDown(() async {
      await Process.run('chmod', ['755', locked.path]);
      await directory.delete(recursive: true);
    });

    final unreadable = <String>[];
    final files = await ShareableFile.fromDirectory(directory.path,
        onUnreadable: unreadable.add);
    expect(files.map((f) => f.displayPath), ['open.txt']);
    expect(unreadable, isNotEmpty);
    expect(unreadable.every((path) => path.contains('locked')), isTrue);
    expect(unreadable, isNot(contains(directory.path)));
    await expectLater(ShareableFile.fromDirectory(directory.path),
        throwsA(isA<FileSystemException>()));
  }, skip: Platform.isWindows ? 'POSIX permissions only' : false);

  test('batched stats keep case-insensitive ordering and report progress',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap_batches');
    addTearDown(() => directory.delete(recursive: true));
    await Directory('${directory.path}/Sub').create();
    final expected = <String>[];
    for (var i = 0; i < 150; i++) {
      final name = '${i.isEven ? 'F' : 'f'}${i.toString().padLeft(3, '0')}';
      final relative = i % 3 == 0 ? 'Sub/$name' : name;
      await File('${directory.path}/$relative').writeAsString('x' * (i % 7));
      expected.add(relative);
    }
    expected.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final progress = <int>[];
    final files = await ShareableFile.fromDirectory(directory.path,
        statBatchSize: 7, onProgress: progress.add);
    expect(files.map((f) => f.displayPath), expected);
    expect(progress.last, 150);
    for (var i = 1; i < progress.length; i++) {
      expect(progress[i], greaterThanOrEqualTo(progress[i - 1]));
    }
    expect(progress.length, greaterThan(2));
    final defaultBatch = await ShareableFile.fromDirectory(directory.path);
    expect(defaultBatch.map((f) => f.displayPath), expected);
    expect(defaultBatch.map((f) => f.size), files.map((f) => f.size));
  });

  test('a cancelled folder scan stops with DirectoryScanCancelledException',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap_cancel');
    addTearDown(() => directory.delete(recursive: true));
    for (var i = 0; i < 20; i++) {
      await File('${directory.path}/f$i').writeAsString('$i');
    }
    var cancelled = false;
    await expectLater(
        ShareableFile.fromDirectory(directory.path,
            statBatchSize: 4,
            onProgress: (_) => cancelled = true,
            isCancelled: () => cancelled),
        throwsA(isA<DirectoryScanCancelledException>()));
  });

  test('duplicate selection reports every skipped file, even shared names',
      () {
    final kept = ShareableFile(name: 'a.txt', size: 1, path: '/x/a.txt');
    final dup = ShareableFile(name: 'a.txt', size: 1, path: '/x/./a.txt');
    final other = ShareableFile(name: 'b.txt', size: 1, path: '/x/b.txt');
    final skipped = <ShareableFile>[];
    final unique = uniqueShareableFiles([dup, other],
        existing: [kept], onSkipped: skipped.add);
    expect(unique, [other]);
    expect(skipped, [dup]);
  });
}
