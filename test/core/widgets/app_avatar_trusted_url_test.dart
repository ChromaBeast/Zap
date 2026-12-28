import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_avatar.dart';

void main() {
  test('bundled avatars and Google account photos load', () {
    for (final url in [
      'assets/avatars/fox.png?bg=blue',
      'https://lh3.googleusercontent.com/a/photo=s96-c',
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
      'https://1.2.3.4.bc.googleusercontent.com/a',
      'file:///data/data/app/secret',
    ]) {
      expect(trustedAvatarUrl(url), isNull, reason: '$url');
    }
  });
}
