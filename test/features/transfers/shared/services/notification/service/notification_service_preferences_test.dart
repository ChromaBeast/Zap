import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('notification_service_prefs_test');
    NotificationService.resetLifecycleForTesting();
  });

  NotificationService createService() => NotificationService(
        storage: storage,
        foregroundMessages: const Stream<RemoteMessage>.empty(),
        openedAppMessages: const Stream<RemoteMessage>.empty(),
        tokenRefreshes: const Stream<String>.empty(),
        initialMessageProvider: () async => null,
        tokenProvider: () async => 'token',
        backgroundMessageRegistrar: (_) {},
        tokenSyncOverride: (_) {},
        skipPlatformInitializationForTesting: true,
      );

  group('notificationPreferences defaults', () {
    test('fresh storage reports every alert enabled and overrides off', () {
      final service = createService();

      expect(service.requestNotificationAlertsEnabled, isTrue);
      expect(service.transferProgressNotificationAlertsEnabled, isTrue);
      expect(service.transferCompletionNotificationAlertsEnabled, isTrue);

      final prefs = service.notificationPreferences;
      expect(prefs.quietHoursStart, isNull);
      expect(prefs.quietHoursEnd, isNull);
      expect(prefs.friendOverridesEnabled, isFalse);
      expect(prefs.deviceOverridesEnabled, isFalse);
      expect(prefs.friendOverrides, isEmpty);
      expect(prefs.deviceOverrides, isEmpty);
    });

    test('poisoned storage falls back to safe defaults instead of throwing',
        () async {
      await storage.write('notification.requestAlertsEnabled', 'yes');
      await storage.write('notification.progressAlertsEnabled', 1);
      await storage.write('notification.completionAlertsEnabled', 'nope');
      await storage.write('notification.friendRulesV2', <String>[]);
      await storage.write('notification.deviceRulesV2', 42);

      final service = createService();

      expect(service.requestNotificationAlertsEnabled, isTrue);
      expect(service.transferProgressNotificationAlertsEnabled, isTrue);
      expect(service.transferCompletionNotificationAlertsEnabled, isTrue);
      expect(service.notificationPreferences.friendOverrides, isEmpty);
      expect(service.notificationPreferences.deviceOverrides, isEmpty);
    });
  });

  group('updateNotificationPreferences', () {
    test('persists every field', () async {
      final service = createService();

      await service.updateNotificationPreferences(
        requestAlertsEnabled: false,
        progressAlertsEnabled: false,
        completionAlertsEnabled: false,
        quietHoursStart: '22:00',
        quietHoursEnd: '07:00',
        friendOverridesEnabled: true,
        deviceOverridesEnabled: true,
      );

      final prefs = service.notificationPreferences;
      expect(prefs.requestAlertsEnabled, isFalse);
      expect(prefs.progressAlertsEnabled, isFalse);
      expect(prefs.completionAlertsEnabled, isFalse);
      expect(prefs.quietHoursStart, '22:00');
      expect(prefs.quietHoursEnd, '07:00');
      expect(prefs.friendOverridesEnabled, isTrue);
      expect(prefs.deviceOverridesEnabled, isTrue);
    });

    test('partial update merges with previously stored values', () async {
      final service = createService();
      await service.updateNotificationPreferences(
        completionAlertsEnabled: false,
        quietHoursStart: '23:00',
        quietHoursEnd: '05:00',
      );

      await service.updateNotificationPreferences(requestAlertsEnabled: false);

      final prefs = service.notificationPreferences;
      expect(prefs.requestAlertsEnabled, isFalse);
      expect(prefs.progressAlertsEnabled, isTrue);
      expect(prefs.completionAlertsEnabled, isFalse);
      expect(prefs.quietHoursStart, '23:00');
      expect(prefs.quietHoursEnd, '05:00');
    });

    test('clearQuietHours removes stored window', () async {
      final service = createService();
      await service.updateNotificationPreferences(
        quietHoursStart: '01:00',
        quietHoursEnd: '02:00',
      );
      await service.updateNotificationPreferences(clearQuietHours: true);

      final prefs = service.notificationPreferences;
      expect(prefs.quietHoursStart, isNull);
      expect(prefs.quietHoursEnd, isNull);
    });

    test('disabling alerts completes without pending notifications', () async {
      final service = createService();

      await service.updateNotificationPreferences(requestAlertsEnabled: false);
      await service.updateNotificationPreferences(
          progressAlertsEnabled: false);

      expect(service.requestNotificationAlertsEnabled, isFalse);
      expect(service.transferProgressNotificationAlertsEnabled, isFalse);
      expect(service.transferCompletionNotificationAlertsEnabled, isTrue);
    });
  });

  group('friend overrides', () {
    test('upsert adds then replaces an override', () async {
      final service = createService();

      await service.upsertFriendOverride(
        'friend-1',
        const NotificationPreferenceOverride(requestAlertsEnabled: false),
      );
      expect(
        service.notificationPreferences.friendOverrides['friend-1']
            ?.requestAlertsEnabled,
        isFalse,
      );

      await service.upsertFriendOverride(
        'friend-1',
        const NotificationPreferenceOverride(progressAlertsEnabled: false),
      );

      final stored =
          service.notificationPreferences.friendOverrides['friend-1'];
      expect(stored?.requestAlertsEnabled, isNull);
      expect(stored?.progressAlertsEnabled, isFalse);
    });

    test('upserting an empty override removes the entry', () async {
      final service = createService();
      await service.upsertFriendOverride(
        'friend-1',
        const NotificationPreferenceOverride(completionAlertsEnabled: false),
      );

      await service.upsertFriendOverride(
          'friend-1', const NotificationPreferenceOverride());

      expect(service.notificationPreferences.friendOverrides, isEmpty);
    });

    test('removeFriendOverride deletes only existing entries', () async {
      final service = createService();
      await service.upsertFriendOverride(
        'friend-1',
        const NotificationPreferenceOverride(requestAlertsEnabled: false),
      );

      await service.removeFriendOverride('friend-2');
      expect(service.notificationPreferences.friendOverrides, hasLength(1));

      await service.removeFriendOverride('friend-1');
      expect(service.notificationPreferences.friendOverrides, isEmpty);
    });

    test('lookup trims ids and rejects blank ones', () async {
      final service = createService();
      await service.upsertFriendOverride(
        '  friend-1  ',
        const NotificationPreferenceOverride(requestAlertsEnabled: false),
      );

      expect(service.notificationPreferences.friendOverrides.keys,
          ['friend-1']);
      expect(service.friendOverride('friend-1'), isNotNull);
      expect(service.friendOverride('   '), isNull);
      expect(service.friendOverride('missing'), isNull);
    });
  });

  group('device overrides', () {
    test('upsert adds and empty override removes entries', () async {
      final service = createService();

      await service.upsertDeviceOverride(
        'device-1',
        const NotificationPreferenceOverride(progressAlertsEnabled: false),
      );
      expect(
        service.deviceOverride('device-1')?.progressAlertsEnabled,
        isFalse,
      );

      await service.upsertDeviceOverride(
          'device-1', const NotificationPreferenceOverride());

      expect(service.notificationPreferences.deviceOverrides, isEmpty);
    });

    test('upsert ignores blank ids and remove tolerates missing ones',
        () async {
      final service = createService();

      await service.upsertDeviceOverride(
        '   ',
        const NotificationPreferenceOverride(progressAlertsEnabled: false),
      );
      expect(service.notificationPreferences.deviceOverrides, isEmpty);

      await service.removeDeviceOverride('never-added');
      expect(service.notificationPreferences.deviceOverrides, isEmpty);
    });

    test('upserted overrides survive a fresh service on the same storage',
        () async {
      final service = createService();
      await service.upsertDeviceOverride(
        'device-9',
        const NotificationPreferenceOverride(
          requestAlertsEnabled: false,
          progressAlertsEnabled: false,
          completionAlertsEnabled: false,
        ),
      );
      await service.updateNotificationPreferences(deviceOverridesEnabled: true);

      final reloaded = createService();

      expect(reloaded.notificationPreferences.deviceOverridesEnabled, isTrue);
      final stored = reloaded.deviceOverride('device-9');
      expect(stored?.requestAlertsEnabled, isFalse);
      expect(stored?.progressAlertsEnabled, isFalse);
      expect(stored?.completionAlertsEnabled, isFalse);
    });
  });
}
