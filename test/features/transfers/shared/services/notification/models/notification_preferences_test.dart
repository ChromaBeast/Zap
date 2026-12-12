import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

import '../../../../../../shared/get_storage_test_support.dart';

const _friendRulesKey = 'notification.friendRulesV2';
const _deviceRulesKey = 'notification.deviceRulesV2';

void main() {
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('notification_prefs_models');
  });

  NotificationPreferencesStore buildStore() =>
      NotificationPreferencesStore(storage: storage);

  group('NotificationPreferenceOverride', () {
    test('isEmpty is true only when every field is null', () {
      expect(const NotificationPreferenceOverride().isEmpty, isTrue);
      expect(
        const NotificationPreferenceOverride(requestAlertsEnabled: true)
            .isEmpty,
        isFalse,
      );
      expect(
        const NotificationPreferenceOverride(progressAlertsEnabled: false)
            .isEmpty,
        isFalse,
      );
      expect(
        const NotificationPreferenceOverride(completionAlertsEnabled: true)
            .isEmpty,
        isFalse,
      );
    });

    test('copyWith preserves fields when args omitted', () {
      const original = NotificationPreferenceOverride(
        requestAlertsEnabled: false,
        progressAlertsEnabled: true,
      );
      final copied = original.copyWith(completionAlertsEnabled: false);

      expect(copied.requestAlertsEnabled, isFalse);
      expect(copied.progressAlertsEnabled, isTrue);
      expect(copied.completionAlertsEnabled, isFalse);
    });

    test('copyWith overrides provided fields', () {
      const original = NotificationPreferenceOverride(
        requestAlertsEnabled: true,
        progressAlertsEnabled: true,
        completionAlertsEnabled: true,
      );
      final copied = original.copyWith(progressAlertsEnabled: false);

      expect(copied.requestAlertsEnabled, isTrue);
      expect(copied.progressAlertsEnabled, isFalse);
      expect(copied.completionAlertsEnabled, isTrue);
    });

    test('toJson omits null fields and fromJson restores them', () {
      const partial = NotificationPreferenceOverride(
        requestAlertsEnabled: false,
      );
      final json = partial.toJson();

      expect(json.keys, ['requestAlertsEnabled']);
      expect(NotificationPreferenceOverride.fromJson(json).requestAlertsEnabled,
          isFalse);
      expect(
          NotificationPreferenceOverride.fromJson(json).progressAlertsEnabled,
          isNull);
      expect(NotificationPreferenceOverride.fromJson(json), isNot(isEmpty));
    });

    test('fromJson of an empty map yields an empty override', () {
      final override =
          NotificationPreferenceOverride.fromJson(const <dynamic, dynamic>{});

      expect(override.isEmpty, isTrue);
      expect(override.toJson(), isEmpty);
    });
  });

  group('NotificationPreferencesSnapshot', () {
    test('defaults disable overrides and leave quiet hours unset', () {
      const snapshot = NotificationPreferencesSnapshot(
        requestAlertsEnabled: true,
        progressAlertsEnabled: true,
        completionAlertsEnabled: true,
      );

      expect(snapshot.quietHoursStart, isNull);
      expect(snapshot.quietHoursEnd, isNull);
      expect(snapshot.friendOverridesEnabled, isFalse);
      expect(snapshot.deviceOverridesEnabled, isFalse);
      expect(snapshot.friendOverrides, isEmpty);
      expect(snapshot.deviceOverrides, isEmpty);
    });

    test('anyEnabled reflects each alert flag', () {
      const allOff = NotificationPreferencesSnapshot(
        requestAlertsEnabled: false,
        progressAlertsEnabled: false,
        completionAlertsEnabled: false,
      );
      expect(allOff.anyEnabled, isFalse);
      expect(
        allOff.copyWith(progressAlertsEnabled: true).anyEnabled,
        isTrue,
      );
    });

    test('copyWith keeps unspecified values including maps', () {
      const friendOverrides = {
        'friend-1': NotificationPreferenceOverride(requestAlertsEnabled: false)
      };
      final snapshot = NotificationPreferencesSnapshot(
        requestAlertsEnabled: true,
        progressAlertsEnabled: false,
        completionAlertsEnabled: true,
        quietHoursStart: '22:00',
        quietHoursEnd: '07:00',
        friendOverridesEnabled: true,
        deviceOverridesEnabled: true,
        friendOverrides: friendOverrides,
      ).copyWith(requestAlertsEnabled: false);

      expect(snapshot.requestAlertsEnabled, isFalse);
      expect(snapshot.progressAlertsEnabled, isFalse);
      expect(snapshot.completionAlertsEnabled, isTrue);
      expect(snapshot.quietHoursStart, '22:00');
      expect(snapshot.quietHoursEnd, '07:00');
      expect(snapshot.friendOverridesEnabled, isTrue);
      expect(snapshot.deviceOverridesEnabled, isTrue);
      expect(snapshot.friendOverrides, same(friendOverrides));
      expect(snapshot.deviceOverrides, isEmpty);
    });

    test('clearQuietHours wins over supplied values', () {
      const snapshot = NotificationPreferencesSnapshot(
        requestAlertsEnabled: true,
        progressAlertsEnabled: true,
        completionAlertsEnabled: true,
        quietHoursStart: '22:00',
        quietHoursEnd: '07:00',
      );
      final cleared = snapshot.copyWith(
        clearQuietHours: true,
        quietHoursStart: '01:00',
        quietHoursEnd: '02:00',
      );

      expect(cleared.quietHoursStart, isNull);
      expect(cleared.quietHoursEnd, isNull);
      expect(snapshot.quietHoursStart, '22:00');
    });
  });

  group('NotificationPreferencesStore', () {
    test('fresh storage yields permissive defaults', () {
      final snapshot = buildStore().read();

      expect(snapshot.requestAlertsEnabled, isTrue);
      expect(snapshot.progressAlertsEnabled, isTrue);
      expect(snapshot.completionAlertsEnabled, isTrue);
      expect(snapshot.quietHoursStart, isNull);
      expect(snapshot.quietHoursEnd, isNull);
      expect(snapshot.friendOverridesEnabled, isFalse);
      expect(snapshot.deviceOverridesEnabled, isFalse);
      expect(snapshot.friendOverrides, isEmpty);
      expect(snapshot.deviceOverrides, isEmpty);
    });

    test('write then read roundtrips a full snapshot', () async {
      final store = buildStore();
      await store.write(const NotificationPreferencesSnapshot(
        requestAlertsEnabled: false,
        progressAlertsEnabled: true,
        completionAlertsEnabled: false,
        quietHoursStart: '23:00',
        quietHoursEnd: '06:30',
        friendOverridesEnabled: true,
        deviceOverridesEnabled: true,
        friendOverrides: {
          'friend-a': NotificationPreferenceOverride(
            requestAlertsEnabled: true,
            completionAlertsEnabled: false,
          ),
        },
        deviceOverrides: {
          'device-b':
              NotificationPreferenceOverride(progressAlertsEnabled: false)
        },
      ));

      final read = store.read();

      expect(read.requestAlertsEnabled, isFalse);
      expect(read.progressAlertsEnabled, isTrue);
      expect(read.completionAlertsEnabled, isFalse);
      expect(read.quietHoursStart, '23:00');
      expect(read.quietHoursEnd, '06:30');
      expect(read.friendOverridesEnabled, isTrue);
      expect(read.deviceOverridesEnabled, isTrue);
      expect(read.friendOverrides['friend-a']?.requestAlertsEnabled, isTrue);
      expect(
          read.friendOverrides['friend-a']?.completionAlertsEnabled, isFalse);
      expect(read.deviceOverrides['device-b']?.progressAlertsEnabled, isFalse);
    });

    test('rules maps drop blank keys, non-map values and empty overrides',
        () async {
      storage.write(_friendRulesKey, <dynamic, dynamic>{
        '': const {'requestAlertsEnabled': true},
        '   ': const {'requestAlertsEnabled': false},
        'not-a-map': 'garbage',
        'empty-override': const <dynamic, dynamic>{},
        'kept': const {'progressAlertsEnabled': false},
      });
      storage.write(_deviceRulesKey, <dynamic, dynamic>{
        'device-1': const {'completionAlertsEnabled': true},
      });

      final read = buildStore().read();

      expect(read.friendOverrides.keys, ['kept']);
      expect(read.friendOverrides['kept']?.progressAlertsEnabled, isFalse);
      expect(read.deviceOverrides.keys, ['device-1']);
    });

    test('read throws on wrong-typed values; safety net lives above the store',
        () async {
      storage.write(_friendRulesKey, <dynamic, dynamic>{
        'friend-1': <dynamic, dynamic>{'requestAlertsEnabled': 'truthy'},
      });
      storage.write('notification.requestAlertsEnabled', 'yes');

      expect(() => buildStore().read(), throwsA(isA<TypeError>()));
    });
  });
}
