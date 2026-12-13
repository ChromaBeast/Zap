part of 'notification_settings_sheet.dart';

class _StatusCard extends StatelessWidget {
  final NotificationPermissionState state;

  const _StatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final textColor = AppTokens.textFor(context);
    final data = _notificationStatusCardData(context, state);

    return Row(
      children: [
        Icon(data.icon, color: data.color, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            data.title,
            style: AppTokens.titleMd.copyWith(color: textColor),
          ),
        ),
      ],
    );
  }
}

({Color color, IconData icon, String title}) _notificationStatusCardData(
  BuildContext context,
  NotificationPermissionState state,
) =>
    switch (state) {
      NotificationPermissionState.notRequired => (
          color: AppTokens.accentFor(context),
          icon: Icons.notifications_active_outlined,
          title: AppCopy.text('ui6a4179d8'),
        ),
      NotificationPermissionState.granted => (
          color: AppTokens.successFor(context),
          icon: Icons.check_circle_outline_rounded,
          title: AppCopy.text('ui59a6ebea'),
        ),
      NotificationPermissionState.denied => (
          color: AppTokens.isDark(context)
              ? AppTokens.signalAmber
              : AppTokens.warningStrong,
          icon: Icons.notifications_off_outlined,
          title: AppCopy.text('uibdb15edc'),
        ),
      NotificationPermissionState.permanentlyDenied => (
          color: AppTokens.dangerFor(context),
          icon: Icons.settings_outlined,
          title: AppCopy.text('ui3fe0ca70'),
        ),
    };
