import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

void main() {
  test('notification settings export as plain values', () {
    const snapshot = NotificationPreferencesSnapshot(
      requestAlertsEnabled: true,
      progressAlertsEnabled: false,
      completionAlertsEnabled: true,
      quietHoursStart: '22:00',
      quietHoursEnd: '07:00',
      friendOverridesEnabled: true,
      friendOverrides: {
        'bob': NotificationPreferenceOverride(requestAlertsEnabled: false),
      },
    );

    expect(snapshot.toJson(), {
      'requestAlertsEnabled': true,
      'progressAlertsEnabled': false,
      'completionAlertsEnabled': true,
      'quietHoursStart': '22:00',
      'quietHoursEnd': '07:00',
      'friendOverridesEnabled': true,
      'deviceOverridesEnabled': false,
      'friendOverrides': {
        'bob': {'requestAlertsEnabled': false},
      },
      'deviceOverrides': <String, dynamic>{},
    });
  });

  test('the export service can be built without reading storage', () {
    var reads = 0;
    UserDataExportService(readLocalPreferences: () {
      reads++;
      return const {};
    });
    expect(reads, 0);
  });
}
