import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/asset_directory.dart';

void main() {
  test('stored PNG avatar ids load the bundled WebP file', () {
    for (final name in [
      'robot',
      'astronaut',
      'cat',
      'gamepad',
      'rocket',
      'vr',
    ]) {
      final bundled =
          AssetDirectory.bundledAvatar('assets/avatars/avatar_$name.png');
      expect(bundled, 'assets/avatars/avatar_$name.webp');
      expect(File(bundled).existsSync(), isTrue, reason: bundled);
    }
  });

  test('non-avatar paths pass through unchanged', () {
    expect(AssetDirectory.bundledAvatar('assets/icons/x.png'),
        'assets/icons/x.png');
    expect(AssetDirectory.bundledAvatar('assets/avatars/a.webp'),
        'assets/avatars/a.webp');
  });

  test('the bundled logo mark exists', () {
    expect(File(AssetDirectory.logoTransparent).existsSync(), isTrue);
  });
}
