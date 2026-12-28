import 'package:flutter_test/flutter_test.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/shared/utils/asset_directory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a stored avatar id is trusted and its file is bundled', () async {
    const id = 'assets/avatars/avatar_cat.png';
    expect(trustedAvatarUrl('$id?bg=blue'), '$id?bg=blue');
    final file = await rootBundle.load(AssetDirectory.bundledAvatar(id));
    expect(file.lengthInBytes, greaterThan(0));
  });

  testWidgets('an untrusted photo is never requested; initials show instead',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: AppAvatar(
            imageUrl: 'https://evil.example/track.png', initials: 'ab'),
      ),
    ));
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.text('AB'), findsOneWidget);
  });

  test('Google account photos are trusted', () {
    for (final url in [
      'https://lh3.googleusercontent.com/a/photo=s96-c',
      'https://lh5.googleusercontent.com/photo.jpg',
    ]) {
      expect(trustedAvatarUrl(url), url);
    }
  });

  test('any other host is dropped', () {
    for (final url in [
      null,
      '',
      'https://evil.example/track.png',
      'http://lh3.googleusercontent.com/a/photo',
      'https://lh3.googleusercontent.com.evil.example/a',
      'https://lh3.googleusercontent.com@evil.example/a',
      'https://lh3.googleusercontent.com:8443/a',
      'https://lh3.googleusercontent.com',
      'https://1.2.3.4.bc.googleusercontent.com/a',
      'file:///data/data/app/secret',
    ]) {
      expect(trustedAvatarUrl(url), isNull, reason: '$url');
    }
  });
}
