import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';
import 'package:zap/shared/services/system/analytics/analytics_service.dart';
import 'package:zap/shared/state/zap.dart';

class _FakeStorage extends Fake implements GetStorage {
  final Map<String, dynamic> data = {};

  @override
  T? read<T>(String key) => data[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    data[key] = value;
  }
}

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });

  tearDown(() async {
    await Zap.reset();
  });

  test('AnalyticsService initializes with disabled collection if opted out', () async {
    final storage = _FakeStorage();
    storage.data[TransferPerformanceReportingService.storageKey] = false;

    final service = AnalyticsService(storage: storage);
    service.onInit();

    expect(service.isCollectionEnabled, isFalse);
    // Safe no-ops when disabled
    await expectLater(service.logScreen('home'), completes);
    await expectLater(
      service.logTransferStarted(
        transferType: 'webrtc',
        fileCount: 1,
        totalBytes: 1024,
      ),
      completes,
    );
    await expectLater(
      service.logTransferCompleted(
        transferType: 'webrtc',
        fileCount: 1,
        totalBytes: 1024,
        duration: const Duration(seconds: 1),
      ),
      completes,
    );
    await expectLater(
      service.logTransferFailed(
        transferType: 'webrtc',
        reason: 'timeout',
      ),
      completes,
    );
    await expectLater(
      service.logFeatureUsed('qr_scan'),
      completes,
    );
  });

  test('AnalyticsService stays disabled when consent is unset', () {
    final service = AnalyticsService(storage: _FakeStorage());
    service.onInit();
    expect(service.isCollectionEnabled, isFalse);
  });

  test('AnalyticsService updates collection state via setCollectionEnabled', () async {
    final storage = _FakeStorage();
    final service = AnalyticsService(storage: storage);
    service.onInit();

    await service.setCollectionEnabled(false);
    expect(service.isCollectionEnabled, isFalse);

    // Calling logging methods never throws
    await service.logScreen('settings');
    await service.logFeatureUsed('share_nearby');
  });

  test('navigationObserver returns null on unsupported platforms or when disabled', () {
    final storage = _FakeStorage();
    final service = AnalyticsService(storage: storage);
    service.onInit();

    // In unit test environment, CapabilityDetector.hasFirebaseAnalyticsSupport() is false
    // unless on mobile / web platform detector.
    final observer = service.navigationObserver;
    expect(observer, isNull);
  });
}
