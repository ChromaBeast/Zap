import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';

import '../../../../../../shared/get_storage_test_support.dart';

class _LocalNotifications implements FlutterLocalNotificationsPlugin {
  NotificationDetails? details;
  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    details = notificationDetails;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Future<void> cancel({required int id, String? tag}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const desktopChannel = MethodChannel('local_notifier');
  final calls = <MethodCall>[];
  late NotificationService service;
  late _LocalNotifications notifications;

  setUp(() async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(desktopChannel, (call) async {
      calls.add(call);
      return true;
    });
    await localNotifier.setup(appName: 'Zap');
    notifications = _LocalNotifications();
    service = NotificationService(
      localNotifications: notifications,
      storage: await initTestStorage('notification_transfer_updates_test'),
      skipPlatformInitializationForTesting: true,
    );
  });

  tearDown(() {
    service.cleanup();
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(desktopChannel, null);
  });

  Future<void> post(TransferNotificationStage stage, {bool ongoing = true}) =>
      service.showTransferNotification(
        title: 'file.zip',
        body: 'Sending',
        transferId: 'transfer-1',
        fileName: 'file.zip',
        progress: 0.2,
        stage: stage,
        ongoing: ongoing,
      );

  test('Windows throttles progress but immediately posts a changed stage',
      () async {
    await post(TransferNotificationStage.transferring);
    final firstCount = calls.length;
    expect(firstCount, greaterThan(0));
    await post(TransferNotificationStage.transferring);
    expect(calls.length, firstCount);
    await post(TransferNotificationStage.failed, ongoing: false);
    expect(calls.length, greaterThan(firstCount));
    final terminalCount = calls.length;
    await post(TransferNotificationStage.transferring);
    expect(calls.length, greaterThan(terminalCount));
  });

  test('disabling progress alerts closes tracked Windows transfers', () async {
    await post(TransferNotificationStage.transferring);
    calls.clear();
    await service.updateNotificationPreferences(progressAlertsEnabled: false);
    expect(calls.any((call) => call.method == 'close'), isTrue);
  });

  test('Android Cancel routes to the isolate that owns active transfers',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await post(TransferNotificationStage.transferring);
    final cancel = notifications.details!.android!.actions!.single;
    expect(cancel.id, NotificationService.cancelTransferActionId);
    expect(cancel.showsUserInterface, isTrue);
  });
}
