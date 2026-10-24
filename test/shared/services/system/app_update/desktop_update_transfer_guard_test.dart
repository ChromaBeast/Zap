import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    ForegroundServiceManager.cancelAppUpdate();
    ForegroundServiceManager.handleInterruption('test_cleanup');
  });
  test('updater cannot reserve while a transfer is active', () async {
    await ForegroundServiceManager.start(transferId: 'active');
    expect(ForegroundServiceManager.tryBeginAppUpdate(), isFalse);
    await ForegroundServiceManager.stop(transferId: 'active');
    expect(ForegroundServiceManager.tryBeginAppUpdate(), isTrue);
  });
  test('handoff prevents new transfers until cancelled', () async {
    expect(ForegroundServiceManager.tryBeginAppUpdate(), isTrue);
    expect(() => ForegroundServiceManager.start(transferId: 'new'),
        throwsStateError);
    expect(ForegroundServiceManager.isRunning, isFalse);
    ForegroundServiceManager.cancelAppUpdate();
    await ForegroundServiceManager.start(transferId: 'new');
    expect(ForegroundServiceManager.isRunning, isTrue);
  });
}
