import 'package:file_picker/file_picker.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/shared/models/shareable_file.dart';

void main() {
  ShareableFile directFile({
    required String name,
    required int size,
  }) {
    return ShareableFile(
      file: PlatformFile(name: name, size: size, path: 'C:/tmp/$name'),
    );
  }

  ShareableFile directoryFile({
    required String name,
    required String relativePath,
    required int size,
  }) {
    return ShareableFile(
      file: PlatformFile(name: name, size: size, path: 'C:/root/$relativePath'),
      relativePath: relativePath,
      sourceRoot: 'C:/root',
    );
  }

  test('sortSelectionFiles supports type and date-added ordering', () {
    final first = directFile(name: 'zeta.jpg', size: 100);
    final second = directFile(name: 'alpha.txt', size: 200);
    final third = directFile(name: 'beta.jpg', size: 150);
    final files = [first, second, third];
    final dateAddedOrder = <String, int>{
      shareableFileSelectionKey(first): 0,
      shareableFileSelectionKey(second): 1,
      shareableFileSelectionKey(third): 2,
    };

    final byType = sortSelectionFiles(
      files,
      mode: SelectionSortMode.type,
      dateAddedOrder: dateAddedOrder,
    );
    expect(
        byType.map((file) => file.name), ['beta.jpg', 'zeta.jpg', 'alpha.txt']);

    final byDateAdded = sortSelectionFiles(
      files,
      mode: SelectionSortMode.dateAdded,
      dateAddedOrder: dateAddedOrder,
    );
    expect(byDateAdded.map((file) => file.name),
        ['beta.jpg', 'alpha.txt', 'zeta.jpg']);
  });

  test('sortSelectionFiles preserves manual ordering', () {
    final files = [
      directFile(name: 'zeta.jpg', size: 100),
      directFile(name: 'alpha.txt', size: 200),
      directFile(name: 'beta.jpg', size: 150),
    ];

    final manual = sortSelectionFiles(files, mode: SelectionSortMode.manual);

    expect(
        manual.map((file) => file.name), ['zeta.jpg', 'alpha.txt', 'beta.jpg']);
  });

  test('groupSelectionFiles groups by type', () {
    final files = [
      directFile(name: 'a.jpg', size: 10),
      directFile(name: 'b.txt', size: 11),
      directFile(name: 'c.png', size: 12),
    ];

    final groups = groupSelectionFiles(files, mode: SelectionGroupMode.type);
    expect(groups.map((group) => group.label), ['JPG', 'PNG', 'TXT']);
    expect(groups.first.files.single.name, 'a.jpg');
  });

  test('groupSelectionFiles groups by path and separates direct picks', () {
    final files = [
      directoryFile(name: 'a.txt', relativePath: 'docs/a.txt', size: 10),
      directoryFile(name: 'b.txt', relativePath: 'docs/sub/b.txt', size: 12),
      directoryFile(name: 'c.txt', relativePath: 'c.txt', size: 14),
      directFile(name: 'd.txt', size: 16),
    ];

    final groups = groupSelectionFiles(files, mode: SelectionGroupMode.path);
    expect(
      groups.map((group) => group.label),
      ['Direct picks', 'Root folder', 'docs', 'docs/sub'],
    );
  });
}
