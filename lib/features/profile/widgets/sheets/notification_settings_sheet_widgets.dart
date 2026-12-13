part of 'notification_settings_sheet.dart';

typedef _UpdatePreferences = Future<void> Function({
  bool? requestAlertsEnabled,
  bool? progressAlertsEnabled,
  bool? completionAlertsEnabled,
});

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({
    required this.preferences,
    required this.feedback,
    required this.isBusy,
    required this.updatePreferences,
    required this.setFeedback,
  });

  final NotificationPreferencesSnapshot preferences;
  final FeedbackSettingsState feedback;
  final bool isBusy;
  final _UpdatePreferences updatePreferences;
  final Future<void> Function({bool? sounds, bool? haptics}) setFeedback;

  @override
  Widget build(BuildContext context) {
    final divider =
        Container(height: 1, color: AppTokens.subtleBorderFor(context));
    return _NotificationPreferenceCard(
      title: AppCopy.text('ui66fb0320'),
      subtitle: AppCopy.text('uic663e65c'),
      children: [
        _NotificationPreferenceTile(
          title: AppCopy.text('uie1ff4a96'),
          subtitle: AppCopy.text('ui87ace084'),
          value: preferences.requestAlertsEnabled,
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(requestAlertsEnabled: value),
        ),
        divider,
        _NotificationPreferenceTile(
          title: AppCopy.text('ui84605b6d'),
          subtitle: AppCopy.text('ui5d8a3798'),
          value: preferences.progressAlertsEnabled,
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(progressAlertsEnabled: value),
        ),
        divider,
        _NotificationPreferenceTile(
          title: AppCopy.text('ui970e09a8'),
          subtitle: AppCopy.text('uibd5cf30d'),
          value: preferences.completionAlertsEnabled,
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(completionAlertsEnabled: value),
        ),
        divider,
        _NotificationPreferenceTile(
          title: AppCopy.text('uid40ba662'),
          subtitle: AppCopy.text('ui9398a773'),
          value: feedback.soundsEnabled,
          onChanged: (value) => setFeedback(sounds: value),
        ),
        divider,
        _NotificationPreferenceTile(
          title: AppCopy.text('uiaf2641f5'),
          subtitle: AppCopy.text('uic21b5ad6'),
          value: feedback.hapticsEnabled,
          onChanged: (value) => setFeedback(haptics: value),
        ),
      ],
    );
  }
}

class _QuietHoursCard extends StatelessWidget {
  const _QuietHoursCard({
    required this.preferences,
    required this.isBusy,
    required this.onEnabledChanged,
    required this.onPickStart,
    required this.onPickEnd,
  });

  final NotificationPreferencesSnapshot preferences;
  final bool isBusy;
  final ValueChanged<bool> onEnabledChanged;
  final VoidCallback onPickStart;
  final VoidCallback onPickEnd;

  @override
  Widget build(BuildContext context) {
    final start = parseQuietHoursTime(preferences.quietHoursStart);
    final end = parseQuietHoursTime(preferences.quietHoursEnd);
    final enabled = start != null && end != null;
    return _NotificationPreferenceCard(
      children: [
        _NotificationPreferenceTile(
          title: AppCopy.text('ui721abce4'),
          subtitle: AppCopy.text('ui9eedccd0'),
          value: enabled,
          onChanged: isBusy ? null : onEnabledChanged,
        ),
        if (enabled) ...[
          _QuietHoursTimeRow(
            label: AppCopy.text('uiQuietHoursStarts'),
            time: start,
            onTap: isBusy ? null : onPickStart,
          ),
          _QuietHoursTimeRow(
            label: AppCopy.text('uiQuietHoursEnds'),
            time: end,
            onTap: isBusy ? null : onPickEnd,
          ),
        ],
      ],
    );
  }
}

class _QuietHoursTimeRow extends StatelessWidget {
  const _QuietHoursTimeRow({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final TimeOfDay time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      leading: const Icon(Icons.schedule_rounded),
      title: label,
      trailing: Text(
        formatQuietHoursTime(context, time),
        style: AppTokens.titleMd.copyWith(color: AppTokens.accentFor(context)),
      ),
      onTap: onTap,
    );
  }
}

class _NotificationPreferenceCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final List<Widget> children;

  const _NotificationPreferenceCard({
    this.title,
    this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final subtitle = this.subtitle;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Text(
              title,
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
                height: 1.4,
              ),
            ),
          ],
          if (title != null || subtitle != null) const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _NotificationPreferenceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _NotificationPreferenceTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: AppToggle(
        label: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
