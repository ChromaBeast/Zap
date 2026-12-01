import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/asset_directory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stored PNG avatar ids load a bundled WebP file', () async {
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
      final data = await rootBundle.load(bundled);
      expect(data.lengthInBytes, greaterThan(0), reason: bundled);
    }
  });

  test('non-avatar paths pass through unchanged', () {
    expect(AssetDirectory.bundledAvatar('assets/icons/x.png'),
        'assets/icons/x.png');
    expect(AssetDirectory.bundledAvatar('assets/avatars/a.webp'),
        'assets/avatars/a.webp');
  });

  test('the logo mark is bundled and the unused icons are not', () async {
    final mark = await rootBundle.load(AssetDirectory.logoTransparent);
    expect(mark.lengthInBytes, greaterThan(0));
    await expectLater(
      () => rootBundle.load('assets/icons/zap_logo_v2_source.png'),
      throwsA(isA<FlutterError>()),
    );
  });
}
