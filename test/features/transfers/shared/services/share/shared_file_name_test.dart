import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/share/shared_file_name.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zap_shared_name');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('a file without an extension gets its own name back', () {
    final marked = File('${dir.path}/Makefile$sharedNoExtensionMarker')
      ..writeAsStringSync('all:');

    final path = restoreSharedFileName(marked.path);

    expect(path, '${dir.path}/Makefile');
    expect(File(path).readAsStringSync(), 'all:');
    // The same share can be delivered twice.
    expect(restoreSharedFileName(marked.path), path);
  });

  test('other paths are left alone', () {
    expect(restoreSharedFileName('${dir.path}/a.pdf'), '${dir.path}/a.pdf');
    expect(restoreSharedFileName(''), '');
    final missing = '${dir.path}/gone$sharedNoExtensionMarker';
    expect(restoreSharedFileName(missing), missing);
  });

  test('Android checks share intents before the plugins read them', () {
    const sources = 'android/app/src/main/kotlin/com/sheersh/zap';
    final guard = File('$sources/SharedIntentGuard.kt').readAsStringSync();
    expect(guard, contains('"$sharedNoExtensionMarker"'));

    final activity = File('$sources/MainActivity.kt').readAsStringSync();
    for (final handler in [
      'onCreate(savedInstanceState)',
      'onNewIntent(intent)'
    ]) {
      final handOver = activity.indexOf('super.$handler');
      expect(handOver, isPositive);
      final start = activity.lastIndexOf('override fun', handOver);
      expect(activity.substring(start, handOver),
          contains('SharedIntentGuard.secure(this, intent)'));
    }
  });
}
