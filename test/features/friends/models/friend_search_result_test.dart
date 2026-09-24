import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';

void main() {
  test('search result shows the display name and matched handle', () {
    final result = FriendSearchResult.fromCallable({
      'status': 'found',
      'displayName': 'Alice Smith',
      'identifier': '@alice_smith',
      'matchedBy': 'handle',
      'relationship': 'eligible',
      'canRequest': true,
      'acceptsInvites': true,
      'lookupToken': 'opaque-token',
    });

    expect(result.displayName, 'Alice Smith');
    expect(result.primaryLabel, 'Alice Smith');
    expect(result.matchingIdentifier, '@alice_smith');
    expect(result.canSendRequest, isTrue);
  });

  test('sent request state disables the Add action', () {
    const result = FriendSearchResult(
      kind: FriendSearchKind.found,
      email: '',
      identifier: '@alice_smith',
      displayName: 'Alice Smith',
      canRequest: true,
      lookupToken: 'opaque-token',
    );

    final sent = result.copyWith(
      relationship: FriendRelationshipState.outgoingRequest,
    );

    expect(sent.hasOutgoingRequest, isTrue);
    expect(sent.canSendRequest, isFalse);
  });
}
