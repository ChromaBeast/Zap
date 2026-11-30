import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/widgets/identity/deterministic_avatar.dart';

void main() {
  group('DeterministicAvatarIcon', () {
    test('prefers uid over email and display name', () {
      final resolved = DeterministicAvatarIcon.resolve(
        uid: 'uid-a',
        email: 'other@example.com',
        displayName: 'Someone Else',
      );
      final sameUid = DeterministicAvatarIcon.resolve(
        uid: 'uid-a',
        email: 'different@example.com',
        displayName: 'Another Name',
      );

      expect(resolved, sameUid);
    });

    test('falls back to email, then display name', () {
      final emailIcon = DeterministicAvatarIcon.resolve(
        email: 'person@example.com',
        displayName: 'Display Name',
      );
      final sameEmail = DeterministicAvatarIcon.resolve(
        email: 'person@example.com',
      );
      final displayNameIcon = DeterministicAvatarIcon.resolve(
        displayName: 'Display Name',
      );

      expect(emailIcon, sameEmail);
      expect(displayNameIcon, isA<IconData>());
    });
  });
}
