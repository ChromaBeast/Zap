import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/utils/handle_claim_gate.dart';

void main() {
  HandleGateAction gate({
    bool verified = true,
    required bool? hasHandle,
    bool onSetup = false,
  }) =>
      handleGateAction(
        hasVerifiedSession: verified,
        hasHandle: hasHandle,
        onHandleSetup: onSetup,
      );

  test('verified accounts confirmed to have no handle must claim one', () {
    expect(gate(hasHandle: false), HandleGateAction.claimHandle);
    expect(gate(hasHandle: false, onSetup: true), HandleGateAction.none);
  });

  test('a failed lookup never sends an account to handle setup', () {
    expect(gate(hasHandle: null), HandleGateAction.none);
    expect(gate(hasHandle: null, onSetup: true), HandleGateAction.none);
  });

  test('an account with a handle is let out of handle setup', () {
    expect(gate(hasHandle: true), HandleGateAction.none);
    expect(gate(hasHandle: true, onSetup: true), HandleGateAction.leaveSetup);
  });

  test('unverified sessions pass the gate', () {
    expect(gate(verified: false, hasHandle: false), HandleGateAction.none);
    expect(
      gate(verified: false, hasHandle: true, onSetup: true),
      HandleGateAction.none,
    );
  });

  test('each action maps to the route the router uses', () {
    expect(HandleGateAction.none.route, isNull);
    expect(HandleGateAction.claimHandle.route, AppRoutes.handleSetup);
    expect(HandleGateAction.leaveSetup.route, AppRoutes.navigation);
  });
}
