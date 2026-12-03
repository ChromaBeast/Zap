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
  final shown =
      <({int id, String? title, String? body, NotificationDetails? details})>[];
  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    details = notificationDetails;
    shown.add((id: id, title: title, body: body, details: notificationDetails));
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

  bool toasted() => calls.any((call) => call.method == 'notify');

  test('Windows shows no toast for progress, only for the result', () async {
    await post(TransferNotificationStage.connecting);
    await post(TransferNotificationStage.transferring);
    expect(toasted(), isFalse);
    await post(TransferNotificationStage.completed, ongoing: false);
    expect(toasted(), isTrue);
  });

  test('Windows toasts a failed transfer', () async {
    await post(TransferNotificationStage.failed, ongoing: false);
    expect(toasted(), isTrue);
  });

  test('Android Cancel routes to the isolate that owns active transfers',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await post(TransferNotificationStage.transferring);
    final cancel = notifications.details!.android!.actions!.single;
    expect(cancel.id, NotificationService.cancelTransferActionId);
    expect(cancel.showsUserInterface, isTrue);
  });

  test('Android progress is silent, on its own channel, with a percent',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await post(TransferNotificationStage.transferring);
    final shown = notifications.shown.last;
    final android = shown.details!.android!;
    expect(android.channelId, ZapNotificationChannels.progress);
    expect(android.importance, Importance.low);
    expect(android.ongoing, isTrue);
    expect(android.groupKey, isNull);
    expect(shown.body, 'Sending · 20%');
  });

  test('Android results alert once, bundle, and offer View history', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await service.completeTransferNotification(
      transferId: 'transfer-1',
      fileName: 'file.zip',
      isDownload: true,
    );
    final result =
        notifications.shown.firstWhere((item) => item.title == 'file.zip');
    final android = result.details!.android!;
    expect(result.body, 'Saved on this device');
    expect(android.channelId, ZapNotificationChannels.results);
    expect(android.groupKey, ZapNotificationChannels.resultsGroupKey);
    expect(android.autoCancel, isTrue);
    expect(android.timeoutAfter, isNull);
    expect(android.actions!.single.title, 'View history');
    final summary = notifications.shown.last.details!.android!;
    expect(summary.setAsGroupSummary, isTrue);
  });

  test('a failure keeps the caller reason in the expanded text', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await service.failTransferNotification(
      transferId: 'transfer-1',
      fileName: 'file.zip',
      isDownload: false,
      status: 'Recipient could not save the file',
    );
    final result =
        notifications.shown.firstWhere((item) => item.title == 'file.zip');
    expect(result.body, 'Could not send this file');
    final style =
        result.details!.android!.styleInformation! as BigTextStyleInformation;
    expect(style.bigText, contains('Recipient could not save the file'));
  });
}
