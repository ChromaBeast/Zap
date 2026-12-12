import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/person_link.dart';

void main() {
  test('parses a person code case-insensitively and searches by handle', () {
    final link = PersonLink.tryParse('Zap://person?uid=u1&handle=ana&name=Ana');
    expect(link?.uid, 'u1');
    expect(link?.name, 'Ana');
    expect(link?.searchQuery, '@ana');
  });

  test('falls back to email, and a uid-only code is not searchable', () {
    expect(PersonLink.tryParse('zap://person?uid=u1&email=a@b.co')?.searchQuery,
        'a@b.co');
    final uidOnly = PersonLink.tryParse('zap://person?uid=u1');
    expect(uidOnly, isNotNull);
    expect(uidOnly!.searchQuery, isNull);
  });

  test('rejects foreign and empty codes', () {
    expect(PersonLink.tryParse('zap://connect?id=d'), isNull);
    expect(PersonLink.tryParse('zap://person'), isNull);
    expect(PersonLink.tryParse('https://x.y/?uid=u1'), isNull);
  });

  test('take() hands the link out once', () {
    final link = PersonLink(uid: 'u1');
    expect(link.take(), isTrue);
    expect(link.take(), isFalse);
  });
}
