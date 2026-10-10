import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';

void main() {
  final request = FriendRequest(
    id: 'friend',
    fromUserId: 'sender',
    fromEmail: 'sender@example.com',
    fromDisplayName: 'Sender',
    toUserId: 'recipient',
    toEmail: 'recipient@example.com',
    toDisplayName: 'Recipient',
    toIdentifier: '@recipient',
    createdAt: DateTime.utc(2026, 10, 10),
  );

  test('cache round trip preserves both participants and request timestamp',
      () {
    expect(FriendRequest.fromJson(request.toJson()).toJson(), request.toJson());
    final firestore = request.toFirestore();
    expect(firestore['createdAt'], isA<FieldValue>());
    firestore['createdAt'] = Timestamp.fromDate(request.createdAt);
    final restored = FriendRequest.fromFirestore(firestore, request.id);
    expect(restored.createdAt.isAtSameMomentAs(request.createdAt), isTrue);
    expect(restored.copyWith(createdAt: request.createdAt).toJson(),
        request.toJson());
  });

  test('partial legacy records retain safe defaults and a usable timestamp',
      () {
    final before = DateTime.now();
    final cached =
        FriendRequest.fromJson({'id': 'legacy', 'createdAt': 'invalid'});
    final remote = FriendRequest.fromFirestore({}, 'remote');
    for (final record in [cached, remote]) {
      expect(record.fromUserId, '');
      expect(record.toIdentifier, '');
      expect(record.createdAt.isBefore(before), isFalse);
    }
  });

  test('copy preserves unset fields and can replace every participant field',
      () {
    expect(request.copyWith().toJson(), request.toJson());
    final changed = request.copyWith(
        id: 'new',
        fromUserId: 'new-sender',
        fromEmail: 'new@email.test',
        fromDisplayName: 'New sender',
        toUserId: 'new-recipient',
        toEmail: 'recipient@email.test',
        toDisplayName: 'New recipient',
        toIdentifier: '@new',
        createdAt: DateTime.utc(2027));
    expect(changed.toJson(), {
      'id': 'new',
      'fromUserId': 'new-sender',
      'fromEmail': 'new@email.test',
      'fromDisplayName': 'New sender',
      'toUserId': 'new-recipient',
      'toEmail': 'recipient@email.test',
      'toDisplayName': 'New recipient',
      'toIdentifier': '@new',
      'createdAt': DateTime.utc(2027).toIso8601String(),
    });
  });
}
