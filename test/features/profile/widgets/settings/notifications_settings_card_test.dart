import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/widgets/settings/notifications_settings_card.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../profile_test_support.dart';

void main() {
  late ProfileNotifications notifications;
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    notifications =
        ProfileNotifications(ProfileNotificationStorage(), ProfileMessaging());
    Zap.put<PermissionService>(ProfilePermissions());
    Zap.put<NotificationService>(notifications);
    Zap.put<FeedbackSettingsState>(
        FeedbackSettingsState(storage: ProfileNotificationStorage()));
  });
  tearDown(() => Zap.reset());

  testWidgets('one Notifications row summarises state and quiet hours',
      (tester) async {
    await mountSheet(tester, const NotificationsSettingsTile());
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('On'), findsOneWidget);
    expect(find.byType(Switch), findsNothing);

    await notifications.updateNotificationPreferences(
        quietHoursStart: '22:00', quietHoursEnd: '07:00');
    await mountSheet(tester, const NotificationsSettingsTile(key: Key('b')));
    expect(find.text('On · quiet 22:00–07:00'), findsOneWidget);

    await notifications.updateNotificationPreferences(
      requestAlertsEnabled: false,
      progressAlertsEnabled: false,
      completionAlertsEnabled: false,
      clearQuietHours: true,
    );
    await mountSheet(tester, const NotificationsSettingsTile(key: Key('c')));
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('a malformed stored window is left out of the summary',
      (tester) async {
    await notifications.updateNotificationPreferences(
        quietHoursStart: '7pm', quietHoursEnd: '07:00');
    await mountSheet(tester, const NotificationsSettingsTile());
    expect(find.text('On'), findsOneWidget);
  });

  testWidgets('the row opens the sheet and refreshes when it closes',
      (tester) async {
    await mountSheet(tester, const NotificationsSettingsTile());
    await tapProfile(tester, 'Notifications');
    expect(find.byType(NotificationSettingsSheet), findsOneWidget);
    await tapProfile(tester, 'Quiet hours');
    Zap.back();
    await tester.pumpAndSettle();
    expect(find.byType(NotificationSettingsSheet), findsNothing);
    expect(find.text('On · quiet 22:00–07:00'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.lightTheme),
    ('dark', AppTheme.darkTheme),
  ]) {
    testWidgets('renders in the $name theme', (tester) async {
      await mountSheet(tester, const NotificationsSettingsTile(), theme: theme);
      expect(tester.takeException(), isNull);
      expect(find.text('Notifications'), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
    });
  }
}
