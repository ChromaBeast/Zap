import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';

import '../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late SendSchedulePresetService service;

  setUp(() async {
    storage = await initTestStorage('send_schedule_preset_service_test');
    service = SendSchedulePresetService(storage: storage);
    service.onInit();
  });

  test('creates pending scheduled sends and restores them', () {
    final runAt = DateTime(2026, 5, 1, 10);
    final item = service.addScheduled(
      label: 'Morning send',
      runAt: runAt,
      targetUserId: 'user-1',
      targetDeviceId: 'device-1',
      fileCount: 3,
    );

    expect(item.status, ScheduledSendStatus.pending);
    expect(service.scheduled.single.targetDeviceId, 'device-1');

    final restored = SendSchedulePresetService(storage: storage)..onInit();

    expect(restored.scheduled.single.label, 'Morning send');
    expect(restored.scheduled.single.status, ScheduledSendStatus.pending);
  });

  test('supports running completed failed retry and cancelled states', () {
    final item = service.addScheduled(
      label: 'Stateful send',
      runAt: DateTime(2026, 5, 1, 10),
      targetUserId: 'user-1',
      fileCount: 1,
    );

    service.markRunning(item.id);
    expect(service.scheduled.single.status, ScheduledSendStatus.running);
    expect(service.scheduled.single.startedAt, isNotNull);

    service.markFailed(item.id, 'Target offline');
    expect(service.scheduled.single.status, ScheduledSendStatus.failed);
    expect(service.scheduled.single.failureReason, 'Target offline');

    service.retryScheduled(item.id, runAt: DateTime(2026, 5, 1, 11));
    expect(service.scheduled.single.status, ScheduledSendStatus.pending);
    expect(service.scheduled.single.failureReason, isNull);
    expect(service.scheduled.single.completedAt, isNull);

    service.markCompleted(item.id);
    expect(service.scheduled.single.status, ScheduledSendStatus.completed);

    service.cancelScheduled(item.id);
    expect(service.scheduled.single.status, ScheduledSendStatus.cancelled);

    service.clearTerminalScheduled();
    expect(service.scheduled, isEmpty);
  });

  test('reads legacy scheduled sends without status as pending', () async {
    await storage.write('send.scheduled', [
      {
        'id': 'legacy',
        'label': 'Legacy send',
        'runAt': DateTime(2026, 5, 1, 10).millisecondsSinceEpoch,
        'targetUserId': 'user-1',
        'fileCount': 2,
      },
    ]);

    service.onInit();

    expect(service.scheduled.single.id, 'legacy');
    expect(service.scheduled.single.status, ScheduledSendStatus.pending);
  });
}
