import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../profile_test_support.dart';

void main() {
  late ProfilePermissions permissions;
  late ProfileNotifications notifications;
  late ProfileNotificationStorage feedbackStorage;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    permissions = ProfilePermissions();
    notifications =
        ProfileNotifications(ProfileNotificationStorage(), ProfileMessaging());
    feedbackStorage = ProfileNotificationStorage();
    Zap.put<PermissionService>(permissions);
    Zap.put<NotificationService>(notifications);
    Zap.put<FeedbackSettingsState>(
        FeedbackSettingsState(storage: feedbackStorage));
  });
  tearDown(() => Zap.reset());

  AppToggle toggle(WidgetTester tester, String label) =>
      tester.widget<AppToggle>(
          find.byWidgetPredicate((w) => w is AppToggle && w.label == label));

  testWidgets('each switch writes the preference key it always used',
      (tester) async {
    await mountSheet(tester, const NotificationSettingsSheet());
    expect(find.text('Notifications are on'), findsOneWidget);
    final values = notifications.testStorage.values;
    for (final (label, key) in [
      ('Incoming transfer requests', 'notification.requestAlertsEnabled'),
      ('Transfer progress', 'notification.progressAlertsEnabled'),
      ('Transfer completion', 'notification.completionAlertsEnabled'),
    ]) {
      await tapProfile(tester, label);
      expect(toggle(tester, label).value, isFalse);
      expect(values[key], isFalse, reason: key);
    }
    await tapProfile(tester, 'Sound effects');
    await tapProfile(tester, 'Haptic feedback');
    expect(feedbackStorage.values['zap_sfx_enabled'], isFalse);
    expect(feedbackStorage.values['zap_haptics_enabled'], isFalse);
  });

  testWidgets('quiet hours switch on to 22:00–07:00 and set by time picker',
      (tester) async {
    await mountSheet(tester, const NotificationSettingsSheet());
    expect(find.text('Starts'), findsNothing);
    expect(find.byType(TextField), findsNothing);

    await tapProfile(tester, 'Quiet hours');
    NotificationPreferencesSnapshot prefs() =>
        notifications.notificationPreferences;
    expect(
        (prefs().quietHoursStart, prefs().quietHoursEnd), ('22:00', '07:00'));
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);

    await tapProfile(tester, 'Starts');
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), '23');
    await tester.enterText(find.byType(TextField).at(1), '15');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(
        (prefs().quietHoursStart, prefs().quietHoursEnd), ('23:15', '07:00'));
    expect(find.text('23:15'), findsOneWidget);

    await tapProfile(tester, 'Ends');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(prefs().quietHoursEnd, '07:00');

    await tapProfile(tester, 'Quiet hours');
    expect((prefs().quietHoursStart, prefs().quietHoursEnd), (null, null));
    expect(find.text('Starts'), findsNothing);
  });

  testWidgets('the old per-friend and per-device rules are gone',
      (tester) async {
    await mountSheet(tester, const NotificationSettingsSheet());
    expect(find.text('Per-friend overrides'), findsNothing);
    expect(find.text('Per-device overrides'), findsNothing);
  });

  testWidgets('failed save preserves values and reenables controls',
      (tester) async {
    notifications.testStorage.fail = true;
    await mountSheet(tester, const NotificationSettingsSheet());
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
    await mountSheet(tester, const NotificationSettingsSheet());
    await tester.tap(find.text('Transfer progress'));
    await tester.pump();
    expect(toggle(tester, 'Transfer completion').onChanged, isNull);
    expect(toggle(tester, 'Quiet hours').onChanged, isNull);
    notifications.testStorage.pending!.complete();
    await tester.pumpAndSettle();
    expect(toggle(tester, 'Transfer completion').onChanged, isNotNull);
  });

  for (final granted in [true, false]) {
    testWidgets('permission request refreshes token only when granted=$granted',
        (tester) async {
      permissions.state = NotificationPermissionState.denied;
      permissions.grantPermission = granted;
      await mountSheet(tester, const NotificationSettingsSheet());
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
    await mountSheet(tester, const NotificationSettingsSheet());
    expect(find.text('Blocked in system settings'), findsOneWidget);
    await tapProfile(tester, 'Open system settings');
    expect(permissions.settingsCalls, 1);
    permissions.state = NotificationPermissionState.notRequired;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('No extra permission needed'), findsOneWidget);
    expect(find.text('Open system settings'), findsNothing);
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('renders every section in the $name theme', (tester) async {
      permissions.state = NotificationPermissionState.denied;
      await notifications.updateNotificationPreferences(
          quietHoursStart: '22:00', quietHoursEnd: '07:00');
      await mountSheet(tester, const NotificationSettingsSheet(), theme: theme);
      expect(tester.takeException(), isNull);
      for (final text in [
        'Notifications are off',
        'Turn on notifications',
        'Incoming transfer requests',
        'Sound effects',
        'Haptic feedback',
        'Quiet hours',
        '22:00',
        '07:00',
      ]) {
        expect(find.text(text), findsOneWidget, reason: text);
      }
    });
  }
}
