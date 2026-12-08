import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';

class NotificationsSettingsCard extends StatefulWidget {
  const NotificationsSettingsCard({super.key});

  @override
  State<NotificationsSettingsCard> createState() =>
      _NotificationsSettingsCardState();
}

class _NotificationsSettingsCardState extends State<NotificationsSettingsCard> {
  FeedbackSettingsState? _feedback;

  @override
  void initState() {
    super.initState();
    try {
      _feedback = Zap.find<FeedbackSettingsState>();
    } catch (_) {
      _feedback = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final notificationService = NotificationService.to;
    final prefs = notificationService.notificationPreferences;
    final feedback = _feedback;

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          _CompletionAlertsToggle(
            notificationService: notificationService,
            prefs: prefs,
            onChanged: () => setState(() {}),
          ),
          const SettingsHairlineDivider(inset: false),
          _RequestAlertsToggle(
            notificationService: notificationService,
            prefs: prefs,
            onChanged: () => setState(() {}),
          ),
          if (feedback != null) ...[
            const SettingsHairlineDivider(inset: false),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space12,
              ),
              child: AppToggle(
                value: feedback.soundsEnabled,
                onChanged: (val) async {
                  await feedback.setSoundsEnabled(val);
                  setState(() {});
                },
                label: AppCopy.text('uid40ba662'),
                subtitle: AppCopy.text('ui9398a773'),
              ),
            ),
            const SettingsHairlineDivider(inset: false),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space12,
              ),
              child: AppToggle(
                value: feedback.hapticsEnabled,
                onChanged: (val) async {
                  await feedback.setHapticsEnabled(val);
                  setState(() {});
                },
                label: AppCopy.text('uiaf2641f5'),
                subtitle: AppCopy.text('uic21b5ad6'),
              ),
            ),
          ],
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.tune_rounded,
            title: AppCopy.text('uiecb1db73'),
            subtitle: AppCopy.text('ui442ba761'),
            trailing: const AppSettingsChevron(),
            onTap: NotificationSettingsSheet.show,
          ),
        ],
      ),
    );
  }
}

class _CompletionAlertsToggle extends StatelessWidget {
  const _CompletionAlertsToggle({
    required this.notificationService,
    required this.prefs,
    required this.onChanged,
  });

  final NotificationService notificationService;
  final NotificationPreferencesSnapshot prefs;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      child: AppToggle(
        value: prefs.completionAlertsEnabled,
        onChanged: (val) async {
          await notificationService.updateNotificationPreferences(
            completionAlertsEnabled: val,
          );
          onChanged();
        },
        label: AppCopy.text('uia61983c1'),
        subtitle: AppCopy.text('uie72ef35f'),
      ),
    );
  }
}

class _RequestAlertsToggle extends StatelessWidget {
  const _RequestAlertsToggle({
    required this.notificationService,
    required this.prefs,
    required this.onChanged,
  });

  final NotificationService notificationService;
  final NotificationPreferencesSnapshot prefs;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      child: AppToggle(
        value: prefs.requestAlertsEnabled,
        onChanged: (val) async {
          await notificationService.updateNotificationPreferences(
            requestAlertsEnabled: val,
          );
          onChanged();
        },
        label: AppCopy.text('uic07e2bc4'),
        subtitle: AppCopy.text('ui23d195e1'),
      ),
    );
  }
}
