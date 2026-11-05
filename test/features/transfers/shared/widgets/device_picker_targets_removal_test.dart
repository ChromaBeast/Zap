import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_targets.dart';
import 'package:zap/shared/models/device_model.dart';

void main() {
  final device = DeviceModel(
    id: 'emulator-1',
    name: 'sdk_gphone64_arm64',
    os: 'android',
    lastSeen: DateTime(2026, 10, 1),
    isOnline: false,
  );

  test('device targets carry the removal callback', () {
    var removed = 0;
    final target = DevicePickerTargets.device(
      device,
      mode: TransferSendMode.remote,
      sameLocalNetwork: false,
      onTap: () {},
      onRemoveTap: () => removed++,
    );
    target.onRemoveTap!();
    expect(removed, 1);
    expect(target.isOwnDevice, isTrue);
  });

  test('removal is optional', () {
    final target = DevicePickerTargets.device(
      device,
      mode: TransferSendMode.remote,
      sameLocalNetwork: false,
      onTap: () {},
    );
    expect(target.onRemoveTap, isNull);
  });
}
