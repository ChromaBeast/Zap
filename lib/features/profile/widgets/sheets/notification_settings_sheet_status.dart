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
    final textColor = AppTokens.textFor(context);
    final subtitleColor = AppTokens.mutedTextFor(context);
    final data = _notificationStatusCardData(context, state);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppTokens.r12),
            ),
            alignment: Alignment.center,
            child: Icon(data.icon, color: data.color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: AppTokens.titleMd.copyWith(color: textColor),
                ),
                const SizedBox(height: 2),
                Text(
                  data.subtitle,
                  style: AppTokens.bodyMd.copyWith(
                    color: subtitleColor,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _preferencesSummary(preferences),
                  style: AppTokens.bodyMd.copyWith(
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
    _notificationStatusCardData(
  BuildContext context,
  NotificationPermissionState state,
) =>
        switch (state) {
          NotificationPermissionState.notRequired => (
              color: AppTokens.accentFor(context),
              icon: Icons.notifications_active_outlined,
              title: AppCopy.text('ui6a4179d8'),
              subtitle: AppCopy.text('ui3966b4e5'),
            ),
          NotificationPermissionState.granted => (
              color: AppTokens.successFor(context),
              icon: Icons.check_circle_outline_rounded,
              title: AppCopy.text('ui59a6ebea'),
              subtitle: AppCopy.text('uiab0ffc47'),
            ),
          NotificationPermissionState.denied => (
              color: AppTokens.isDark(context)
                  ? AppTokens.signalAmber
                  : AppTokens.warningStrong,
              icon: Icons.notifications_off_outlined,
              title: AppCopy.text('uibdb15edc'),
              subtitle: AppCopy.text('ui81aead6b'),
            ),
          NotificationPermissionState.permanentlyDenied => (
              color: AppTokens.dangerFor(context),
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
