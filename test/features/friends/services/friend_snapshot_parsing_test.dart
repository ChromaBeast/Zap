import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';

Friend? _parse(
  Map<String, dynamic>? data, {
  String docId = 'doc-1',
  String? currentEmail = 'me@example.com',
  Map<String, Friend> previous = const {},
}) =>
    friendFromDocumentData(
      docId,
      data,
      userId: 'me',
      currentEmail: currentEmail,
      previousByUserId: previous,
    );

Friend _friend(String id, String friendUserId, {bool isOnline = false}) =>
    Friend(
      id: id,
      userId: 'me',
      friendUserId: friendUserId,
      friendEmail: '$friendUserId@example.com',
      friendDisplayName: friendUserId,
      addedAt: DateTime(2026),
      isOnline: isOnline,
    );

void main() {
  group('friend document parsing', () {
    test('builds a friend from every field', () {
      final addedAt = DateTime(2026, 3, 4, 5, 6);
      final friend = _parse({
        'userId': 'ana',
        'email': 'ana@example.com',
        'displayName': 'Ana',
        'photoURL': 'https://photo/ana',
        'isFavorite': true,
        'addedAt': Timestamp.fromDate(addedAt),
      }, docId: 'ana')!;

      expect(friend.id, 'ana');
      expect(friend.userId, 'me');
      expect(friend.friendUserId, 'ana');
      expect(friend.friendEmail, 'ana@example.com');
      expect(friend.friendDisplayName, 'Ana');
      expect(friend.photoUrl, 'https://photo/ana');
      expect(friend.isFavorite, isTrue);
      expect(friend.addedAt, addedAt);
      expect(friend.isOnline.value, isFalse);
    });

    test('fills defaults for missing optional fields', () {
      final before = DateTime.now();
      final friend = _parse({'userId': 'ana'})!;

      expect(friend.friendEmail, '');
      expect(friend.friendDisplayName, '');
      expect(friend.photoUrl, isNull);
      expect(friend.isFavorite, isFalse);
      expect(friend.addedAt.isBefore(before), isFalse);
    });

    test('reads the legacy photoUrl spelling', () {
      expect(
          _parse({'userId': 'ana', 'photoUrl': 'legacy'})!.photoUrl, 'legacy');
      expect(
        _parse({
          'userId': 'ana',
          'photoURL': 'current',
          'photoUrl': 'legacy',
        })!
            .photoUrl,
        'current',
      );
    });

    test('keeps the known photo when the document has none', () {
      final previous = {
        'ana': _friend('ana', 'ana').copyWith(photoUrl: 'known'),
      };
      expect(_parse({'userId': 'ana'}, previous: previous)!.photoUrl, 'known');
      expect(
          _parse({'userId': 'ana', 'photoURL': 'new'}, previous: previous)!
              .photoUrl,
          'new');
    });

    test('keeps whether a known friend is online', () {
      final previous = {'ana': _friend('ana', 'ana', isOnline: true)};
      expect(
        _parse({'userId': 'ana'}, previous: previous)!.isOnline.value,
        isTrue,
      );
      expect(
        _parse({'userId': 'bo'}, previous: previous)!.isOnline.value,
        isFalse,
      );
    });

    test('skips a deleted document', () {
      expect(_parse(null), isNull);
    });

    test('skips a document with no friend user', () {
      expect(_parse({'email': 'ana@example.com'}), isNull);
      expect(_parse({'userId': ''}), isNull);
    });

    test('skips a document that points back at this account', () {
      expect(_parse({'userId': 'me'}), isNull);
    });

    test('skips a document with this account\'s email, in any case', () {
      expect(_parse({'userId': 'ana', 'email': 'ME@Example.com'}), isNull);
    });

    test('does not match an empty email when signed in without one', () {
      expect(
        _parse({'userId': 'ana', 'email': ''}, currentEmail: null),
        isNotNull,
      );
    });
  });

  group('one friend per user', () {
    test('keeps distinct users in order', () {
      final friends = oneFriendPerUser([
        _friend('ana', 'ana'),
        _friend('bo', 'bo'),
      ]);
      expect(friends.map((f) => f.friendUserId), ['ana', 'bo']);
    });

    test('prefers the document keyed by the friend uid over a legacy one', () {
      for (final order in [
        [_friend('auto-1', 'ana'), _friend('ana', 'ana')],
        [_friend('ana', 'ana'), _friend('auto-1', 'ana')],
      ]) {
        final friends = oneFriendPerUser(order);
        expect(friends, hasLength(1));
        expect(friends.single.id, 'ana');
      }
    });

    test('keeps the first of two legacy duplicates', () {
      final friends = oneFriendPerUser([
        _friend('auto-1', 'ana'),
        _friend('auto-2', 'ana'),
      ]);
      expect(friends.single.id, 'auto-1');
    });

    test('returns nothing for no documents', () {
      expect(oneFriendPerUser(const []), isEmpty);
    });
  });
}
