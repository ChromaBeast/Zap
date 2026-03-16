import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart') && !f.path.endsWith('.freezed.dart'));
  
  final largeFiles = <String, int>{};
  for (final file in files) {
    final lines = file.readAsLinesSync().length;
    if (lines > 200) {
      largeFiles[file.path] = lines;
    }
  }
  
  final sortedEntries = largeFiles.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  final buffer = StringBuffer();
  for (final entry in sortedEntries) {
    buffer.writeln('${entry.key}: ${entry.value}');
  }
  File('large_files.txt').writeAsStringSync(buffer.toString());
}
