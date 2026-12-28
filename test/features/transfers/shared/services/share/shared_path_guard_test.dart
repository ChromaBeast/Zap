import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zap/features/transfers/shared/services/share/shared_path_guard.dart';

void main() {
  late Directory root;
  late SharedPathGuard guard;

  String file(String relative) {
    final created = File(p.join(root.path, relative))
      ..createSync(recursive: true);
    return created.path;
  }

  setUp(() {
    final temp = Directory.systemTemp.createTempSync('zap_share_guard_');
    root = Directory(temp.resolveSymbolicLinksSync());
    guard = SharedPathGuard(
      privateRoot: p.join(root.path, 'data', 'zap'),
      cacheRoot: p.join(root.path, 'data', 'zap', 'cache'),
    );
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('files outside the app and copies in its cache are allowed', () {
    expect(guard.allows(file('sdcard/photo.jpg')), isTrue);
    expect(guard.allows(file('data/zap/cache/copy.jpg')), isTrue);
  });

  test('private files are refused, however the path is written', () {
    final secret = file('data/zap/databases/zap.sqlite');
    expect(guard.allows(secret), isFalse);
    file('data/zap/cache/copy.jpg');
    expect(
      guard.allows('${root.path}/data/zap/cache/../databases/zap.sqlite'),
      isFalse,
    );
    final link = Link(p.join(root.path, 'link.jpg'))..createSync(secret);
    expect(guard.allows(link.path), isFalse);
    expect(guard.allows(p.join(root.path, 'missing.jpg')), isFalse);
  });
}
