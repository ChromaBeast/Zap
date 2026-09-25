import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/state/zap.dart';

class NotificationsSettingsCard extends StatefulWidget {
  const NotificationsSettingsCard({super.key});

  @override
  State<NotificationsSettingsCard> createState() => _NotificationsSettingsCardState();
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
      elevated: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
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
                setState(() {});
              },
              label: 'Transfer completions',
              subtitle: 'Notify on completed files',
            ),
          ),
          const _HairlineDivider(),
          Padding(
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
                setState(() {});
              },
              label: 'Transfer requests',
              subtitle: 'Alert on incoming files',
            ),
          ),
          if (feedback != null) ...[
            const _HairlineDivider(),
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
                label: 'Sound effects',
                subtitle: 'Play a cue when transfers finish or fail',
              ),
            ),
            const _HairlineDivider(),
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
                label: 'Haptic feedback',
                subtitle: 'Vibration on taps and outcomes',
              ),
            ),
          ],
          const _HairlineDivider(),
          AppSettingsTile(
            icon: Icons.tune_rounded,
            title: 'Quiet hours & overrides',
            subtitle: 'Schedule quiet time and configure per-friend alerts',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: NotificationSettingsSheet.show,
          ),
        ],
      ),
    );

  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      color: AppTokens.inkTertiary.withValues(alpha: 0.2),
    );
  }
}
