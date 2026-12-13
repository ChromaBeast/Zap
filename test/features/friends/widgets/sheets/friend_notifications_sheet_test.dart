import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_toggle.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/sheets/friend_notifications_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../profile/profile_test_support.dart';

void main() {
  late ProfileNotifications notifications;
  final friend = Friend(
      id: 'f',
      userId: 'owner',
      friendUserId: 'friend',
      friendEmail: 'ava@example.com',
      friendDisplayName: 'Ava',
      addedAt: DateTime(2026));
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
    notifications =
        ProfileNotifications(ProfileNotificationStorage(), ProfileMessaging());
    Zap.put<NotificationService>(notifications);
  });
  tearDown(() => Zap.reset());

  AppToggle toggle(WidgetTester tester, String label) =>
      tester.widget<AppToggle>(
          find.byWidgetPredicate((w) => w is AppToggle && w.label == label));

  Future<void> mount(WidgetTester tester) =>
      mountSheet(tester, FriendNotificationsSheet(friend: friend));

  testWidgets('switches start at the user settings and save a friend rule',
      (tester) async {
    await notifications.updateNotificationPreferences(
        progressAlertsEnabled: false);
    await mount(tester);
    expect(toggle(tester, 'Incoming transfer requests').value, isTrue);
    expect(toggle(tester, 'Transfer progress').value, isFalse);
    expect(find.text('Use my settings'), findsNothing);

    await tapProfile(tester, 'Incoming transfer requests');
    final rule = notifications.friendOverride('friend')!;
    expect((
      rule.requestAlertsEnabled,
      rule.progressAlertsEnabled,
      rule.completionAlertsEnabled
    ), (
      false,
      false,
      true
    ));
    expect(
        notifications.notificationPreferences.friendOverridesEnabled, isTrue);
    expect(toggle(tester, 'Incoming transfer requests').value, isFalse);

    await tapProfile(tester, 'Use my settings');
    expect(notifications.friendOverride('friend'), isNull);
    expect(toggle(tester, 'Incoming transfer requests').value, isTrue);
  });

  testWidgets('shows an existing rule', (tester) async {
    await notifications.upsertFriendOverride(
        'friend',
        const NotificationPreferenceOverride(
            requestAlertsEnabled: false,
            progressAlertsEnabled: true,
            completionAlertsEnabled: false));
    await mount(tester);
    expect(toggle(tester, 'Incoming transfer requests').value, isFalse);
    expect(toggle(tester, 'Transfer completion').value, isFalse);
    expect(find.text('Use my settings'), findsOneWidget);
  });
}
