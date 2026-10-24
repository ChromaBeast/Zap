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
}
