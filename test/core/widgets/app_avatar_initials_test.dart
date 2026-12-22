import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_avatar.dart';

void main() {
  test('two initials for a full name, one for an email', () {
    expect(avatarInitials('Alexandrina Okonkwo-Baptiste'), 'AO');
    expect(avatarInitials('sanya joshi'), 'SJ');
    expect(avatarInitials('aditi@example.com'), 'A');
  });

  test('keeps emoji and Indic letters whole', () {
    expect(avatarInitials('मीरा'), 'मी');
    expect(avatarInitials('👩‍💻 Dev'), '👩‍💻D');
  });

  test('blank names give no initials so the person icon shows', () {
    expect(avatarInitials('   '), isEmpty);
  });
}
