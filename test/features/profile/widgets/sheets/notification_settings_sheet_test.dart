import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../profile_test_support.dart';

void main() {
  late ProfilePermissions permissions;
  late ProfileNotifications notifications;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    permissions = ProfilePermissions();
    notifications =
        ProfileNotifications(ProfileNotificationStorage(), ProfileMessaging());
    Zap.put<PermissionService>(permissions);
    Zap.put<NotificationService>(notifications);
  });
  tearDown(() => Zap.reset());

  AppToggle toggle(WidgetTester tester, String label) =>
      tester.widget<AppToggle>(
          find.byWidgetPredicate((w) => w is AppToggle && w.label == label));

  testWidgets('alert categories and quiet window update only their preferences',
      (tester) async {
    await mountProfile(tester, const NotificationSettingsSheet());
    expect(find.text('Notifications are on'), findsOneWidget);
    for (final label in [
      'Incoming transfer requests',
      'Transfer progress',
      'Transfer completion'
    ]) {
      await tapProfile(tester, label);
      expect(toggle(tester, label).value, isFalse);
    }
    expect(find.text('Requests off | Progress off | Completion off'),
        findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), ' 22:30 ');
    await tester.enterText(find.byType(TextField).at(1), ' 07:15 ');
    await tapProfile(tester, 'Save window');
    expect(notifications.notificationPreferences.quietHoursStart, '22:30');
    expect(notifications.notificationPreferences.quietHoursEnd, '07:15');
    await tapProfile(tester, 'Clear quiet hours');
    expect(notifications.notificationPreferences.quietHoursStart, isNull);
    expect(
        notifications.testStorage.writes
            .where((key) => key == 'notification.requestAlertsEnabled'),
        hasLength(5));
  });

  testWidgets('failed save preserves values and reenables controls',
      (tester) async {
    notifications.testStorage.fail = true;
    await mountProfile(tester, const NotificationSettingsSheet());
    await tapProfile(tester, 'Transfer progress');
    expect(toggle(tester, 'Transfer progress').value, isTrue);
    expect(toggle(tester, 'Transfer progress').onChanged, isNotNull);
    expect(notifications.testStorage.writes, isEmpty);
    notifications.testStorage.fail = false;
    await tapProfile(tester, 'Transfer progress');
    expect(toggle(tester, 'Transfer progress').value, isFalse);
  });

  testWidgets('pending save disables switches until it completes',
      (tester) async {
    notifications.testStorage.pending = Completer<void>();
    await mountProfile(tester, const NotificationSettingsSheet());
    await tester.tap(find.text('Transfer progress'));
    await tester.pump();
    expect(toggle(tester, 'Transfer completion').onChanged, isNull);
    notifications.testStorage.pending!.complete();
    await tester.pumpAndSettle();
    expect(toggle(tester, 'Transfer completion').onChanged, isNotNull);
  });

  for (final granted in [true, false]) {
    testWidgets('permission request refreshes token only when granted=$granted',
        (tester) async {
      permissions.state = NotificationPermissionState.denied;
      permissions.grantPermission = granted;
      await mountProfile(tester, const NotificationSettingsSheet());
      expect(find.text('Notifications are off'), findsOneWidget);
      await tapProfile(tester, 'Turn on notifications');
      expect(notifications.testMessaging.refreshes, granted ? 1 : 0);
      expect(
          find.text(granted ? 'Notifications are on' : 'Notifications are off'),
          findsOneWidget);
    });
  }

  testWidgets('permanent denial opens settings and resume reloads permission',
      (tester) async {
    permissions.state = NotificationPermissionState.permanentlyDenied;
    await mountProfile(tester, const NotificationSettingsSheet());
    expect(find.text('Blocked in system settings'), findsOneWidget);
    await tapProfile(tester, 'Open system settings');
    expect(permissions.settingsCalls, 1);
    permissions.state = NotificationPermissionState.notRequired;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('No extra permission needed'), findsOneWidget);
    expect(find.text('Open system settings'), findsNothing);
  });

  testWidgets(
      'overrides show empty states and edit independent friend/device rules',
      (tester) async {
    await mountProfile(tester, const NotificationSettingsSheet());
    await tapProfile(tester, 'Per-friend overrides');
    await tapProfile(tester, 'Manage friend rules');
    expect(find.text('No friends found'), findsOneWidget);
    Zap.back();
    await tester.pumpAndSettle();
    await tapProfile(tester, 'Per-device overrides');
    await tapProfile(tester, 'Manage device rules');
    expect(find.text('No devices found'), findsOneWidget);
    Zap.back();
    await tester.pumpAndSettle();

    final friends = ProfileFriends();
    friends.friends.add(Friend(
        id: 'f',
        userId: 'owner',
        friendUserId: 'friend',
        friendEmail: 'ava@example.com',
        friendDisplayName: 'Ava',
        addedAt: DateTime(2026)));
    final devices = ProfileDevices();
    devices.myDevices.add(DeviceModel(
        id: 'phone',
        name: 'Pixel',
        os: 'Android',
        lastSeen: DateTime.now(),
        isOnline: false));
    Zap.put<FriendsService>(friends);
    Zap.put<DeviceService>(devices);
    await notifications.upsertFriendOverride(
        'friend',
        const NotificationPreferenceOverride(
            requestAlertsEnabled: false,
            progressAlertsEnabled: true,
            completionAlertsEnabled: false));
    await tapProfile(tester, 'Manage friend rules');
    await tapProfile(tester, 'Ava');
    expect(toggle(tester, 'Requests').value, isFalse);
    await tapProfile(tester, 'Requests');
    await tapProfile(tester, 'Progress');
    await tapProfile(tester, 'Completion');
    final friendRule = notifications.friendOverride('friend')!;
    expect((
      friendRule.requestAlertsEnabled,
      friendRule.progressAlertsEnabled,
      friendRule.completionAlertsEnabled
    ), (
      true,
      false,
      true
    ));
    Zap.back();
    await tester.pumpAndSettle();
    await tapProfile(tester, 'Manage device rules');
    await tapProfile(tester, 'Pixel');
    await tapProfile(tester, 'Requests');
    expect(
        notifications.deviceOverride('phone')!.requestAlertsEnabled, isFalse);
    expect(
        notifications.friendOverride('friend')!.requestAlertsEnabled, isTrue);
    Zap.back();
    await tester.pumpAndSettle();
  });
}
