import 'dart:io';

void main() async {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true);
  final largeFiles = <Map<String, dynamic>>[];

  for (var file in files) {
    if (file is File && file.path.endsWith('.dart') && 
        !file.path.endsWith('.g.dart') && !file.path.endsWith('.freezed.dart')) {
      final lines = await file.readAsLines();
      if (lines.length > 200) {
        largeFiles.add({'path': file.path, 'lines': lines.length});
      }
    }
  }

  largeFiles.sort((a, b) => b['lines'].compareTo(a['lines']));

  for (var f in largeFiles) {
    stdout.writeln('${f['path']}: ${f['lines']}');
  }
}
