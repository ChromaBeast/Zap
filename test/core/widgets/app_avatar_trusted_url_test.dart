import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_avatar.dart';

void main() {
  test('only bundled avatars and Google photos are trusted', () {
    expect(
        isTrustedAvatarUrl('assets/avatars/avatar_cat.png?bg=blue'), isTrue);
    expect(
        isTrustedAvatarUrl('https://lh3.googleusercontent.com/a/x=s96-c'),
        isTrue);
    for (final url in [
      '',
      'https://attacker.example/x.png',
      'http://lh3.googleusercontent.com/x',
      'https://lh3.googleusercontent.com.attacker.example/x',
      'https://lh3.googleusercontent.com@attacker.example/x',
      'https://1.2.3.4.bc.googleusercontent.com/x',
    ]) {
      expect(isTrustedAvatarUrl(url), isFalse, reason: url);
    }
  });

  testWidgets('an untrusted picture is not requested; initials show instead',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: AppAvatar(
          imageUrl: 'https://attacker.example/x.png',
          initials: 'AB',
        ),
      ),
    ));
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.text('AB'), findsOneWidget);
  });
}
