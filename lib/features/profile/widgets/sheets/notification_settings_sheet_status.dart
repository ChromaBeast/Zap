part of 'notification_settings_sheet.dart';

class _StatusCard extends StatelessWidget {
  final NotificationPermissionState state;
  final NotificationPreferencesSnapshot preferences;

  const _StatusCard({
    required this.state,
    required this.preferences,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.6);
    final data = _notificationStatusCardData(state);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(data.icon, color: data.color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data.subtitle,
                  style: TextStyle(color: subtitleColor, height: 1.35),
                ),
                const SizedBox(height: 10),
                Text(
                  _preferencesSummary(preferences),
                  style: TextStyle(
                    color: subtitleColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

({Color color, IconData icon, String title, String subtitle})
    _notificationStatusCardData(NotificationPermissionState state) =>
        switch (state) {
          NotificationPermissionState.notRequired => (
              color: AppTheme.primaryColor,
              icon: Icons.notifications_active_outlined,
              title: 'No extra permission needed',
              subtitle:
                  'This device can show AppResources alerts without a separate notification prompt.',
            ),
          NotificationPermissionState.granted => (
              color: const Color(0xFF2E7D32),
              icon: Icons.check_circle_outline_rounded,
              title: 'Notifications are on',
              subtitle: 'Transfer alerts are enabled for this device.',
            ),
          NotificationPermissionState.denied => (
              color: const Color(0xFFEF6C00),
              icon: Icons.notifications_off_outlined,
              title: 'Notifications are off',
              subtitle:
                  'Turn them on to receive transfer requests and progress alerts.',
            ),
          NotificationPermissionState.permanentlyDenied => (
              color: AppTheme.errorColor,
              icon: Icons.settings_outlined,
              title: 'Blocked in system settings',
              subtitle: 'Open system settings to enable notifications again.',
            ),
        };

String _preferencesSummary(NotificationPreferencesSnapshot preferences) {
  final chips = <String>[
    'Requests ${preferences.requestAlertsEnabled ? 'on' : 'off'}',
    'Progress ${preferences.progressAlertsEnabled ? 'on' : 'off'}',
    'Completion ${preferences.completionAlertsEnabled ? 'on' : 'off'}',
  ];
  return chips.join(' | ');
}

