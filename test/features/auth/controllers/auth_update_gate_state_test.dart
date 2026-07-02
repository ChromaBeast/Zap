import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/controllers/auth_update_gate_state.dart';

void main() {
  test('resolves a blocking restart gate', () {
    final state = resolveAuthUpdateGateState(
      isVisible: true,
      isChecking: false,
      isBlockingUpdate: true,
      currentVersionLabel: '1.0.48+48',
      title: 'Update required',
      message: 'Install the latest build.',
      primaryActionLabel: 'Update now',
      canDismiss: false,
      primaryActionEnabled: true,
      onPrimaryAction: () {},
    );

    expect(state, isNotNull);
    expect(state!.isBlockingUpdate, isTrue);
    expect(state.title, 'Update required');
    expect(state.primaryActionLabel, 'Update now');
    expect(state.canDismiss, isFalse);
  });

  test('resolves a checking gate without dismissal', () {
    final state = resolveAuthUpdateGateState(
      isVisible: true,
      isChecking: true,
      isBlockingUpdate: false,
      currentVersionLabel: '1.0.48+48',
      title: 'Checking for updates',
      message: 'Please wait.',
      primaryActionLabel: 'Checking...',
      canDismiss: false,
      primaryActionEnabled: false,
      onPrimaryAction: () {},
    );

    expect(state, isNotNull);
    expect(state!.isChecking, isTrue);
    expect(state.title, 'Checking for updates');
    expect(state.primaryActionLabel, 'Checking...');
    expect(state.canDismiss, isFalse);
  });

  test('returns null when no gate is active', () {
    final state = resolveAuthUpdateGateState(
      isVisible: false,
      isChecking: false,
      isBlockingUpdate: false,
      currentVersionLabel: '1.0.48+48',
      title: 'Hidden',
      message: 'Hidden',
      primaryActionLabel: 'Hidden',
      canDismiss: false,
      primaryActionEnabled: false,
      onPrimaryAction: () {},
    );

    expect(state, isNull);
  });
}
