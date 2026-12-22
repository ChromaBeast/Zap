import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Settings row for notifications (last row of the Transfers card): one row with a short summary that opens
/// [NotificationSettingsSheet], where every notification preference lives.
class NotificationsSettingsTile extends StatefulWidget {
  const NotificationsSettingsTile({super.key});

  @override
  State<NotificationsSettingsTile> createState() =>
      _NotificationsSettingsTileState();
}

class _NotificationsSettingsTileState extends State<NotificationsSettingsTile> {
  Future<void> _open() async {
    await NotificationSettingsSheet.show();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final prefs = NotificationService.to.notificationPreferences;
    return AppSettingsTile(
      icon: LucideIcons.bell,
      title: AppCopy.text('ui381d190f'),
      subtitle: notificationsSummary(context, prefs),
      trailing: const AppSettingsChevron(),
      onTap: _open,
    );
  }
}

/// "On" or "Off", plus the quiet hours window when one is set,
/// e.g. "On · quiet 22:00–07:00".
String notificationsSummary(
  BuildContext context,
  NotificationPreferencesSnapshot prefs,
) {
  final state = AppCopy.text(
    prefs.anyEnabled ? 'uiNotificationsSummaryOn' : 'uiNotificationsSummaryOff',
  );
  final start = parseQuietHoursTime(prefs.quietHoursStart);
  final end = parseQuietHoursTime(prefs.quietHoursEnd);
  if (start == null || end == null || start == end) return state;
  return AppCopy.text('uiNotificationsSummaryQuiet', [
    state,
    formatQuietHoursTime(context, start),
    formatQuietHoursTime(context, end),
  ]);
}
