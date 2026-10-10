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
        borderRadius: BorderRadius.circular(AppTokens.r18),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTokens.r14),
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
                    fontWeight: FontWeight.w700,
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

({
  Color color,
  IconData icon,
  String title,
  String subtitle
}) _notificationStatusCardData(NotificationPermissionState state) =>
    switch (state) {
      NotificationPermissionState.notRequired => (
          color: AppTheme.primaryColor,
          icon: Icons.notifications_active_outlined,
          title: AppCopy.text('ui6a4179d8'),
          subtitle: AppCopy.text('ui3966b4e5'),
        ),
      NotificationPermissionState.granted => (
          color: AppTokens.successStrong,
          icon: Icons.check_circle_outline_rounded,
          title: AppCopy.text('ui59a6ebea'),
          subtitle: AppCopy.text('uiab0ffc47'),
        ),
      NotificationPermissionState.denied => (
          color: AppTokens.signalAmber,
          icon: Icons.notifications_off_outlined,
          title: AppCopy.text('uibdb15edc'),
          subtitle: AppCopy.text('ui81aead6b'),
        ),
      NotificationPermissionState.permanentlyDenied => (
          color: AppTheme.errorColor,
          icon: Icons.settings_outlined,
          title: AppCopy.text('ui3fe0ca70'),
          subtitle: AppCopy.text('uiea76c8ab'),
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
