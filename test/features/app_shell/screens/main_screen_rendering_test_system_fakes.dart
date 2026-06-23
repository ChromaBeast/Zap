part of 'main_screen_rendering_test.dart';

class FakeSystemNoticeService extends Fake
    with ListenableFake
    implements sys.SystemNoticeService {
  @override
  Stream<int> watchUnreadCount() => Stream.value(0);
  @override
  Stream<List<SystemNoticesTableData>> watchNotices() => Stream.value([]);
}

class FakeAppUpdateService extends Fake
    with ListenableFake
    implements AppUpdateService {
  @override
  final showGate = false;
  @override
  final isChecking = false;
  @override
  final isBlockingUpdateRequired = false;
  @override
  final currentVersionLabel = '1.0.0';
  @override
  final title = '';
  @override
  final message = '';
  @override
  final primaryActionLabel = '';
  @override
  final primaryActionEnabled = false;
  @override
  final hasCompletedInitialCheck = false.signal;
}
