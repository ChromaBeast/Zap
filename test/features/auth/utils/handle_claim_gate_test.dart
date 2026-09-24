import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/utils/handle_claim_gate.dart';

void main() {
  test('verified existing accounts without a handle must claim one', () {
    expect(
      accountNeedsHandleClaim(hasVerifiedSession: true, handle: null),
      isTrue,
    );
    expect(
      accountNeedsHandleClaim(hasVerifiedSession: true, handle: '  '),
      isTrue,
    );
  });

  test('unverified sessions and accounts with a handle pass the gate', () {
    expect(
      accountNeedsHandleClaim(hasVerifiedSession: false, handle: null),
      isFalse,
    );
    expect(
      accountNeedsHandleClaim(hasVerifiedSession: true, handle: 'alice_1'),
      isFalse,
    );
  });
}
