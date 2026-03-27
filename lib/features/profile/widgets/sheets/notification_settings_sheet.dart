import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/notification/notification_service.dart';
import 'package:unishare_app/core/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const NotificationSettingsSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState extends State<NotificationSettingsSheet>
    with WidgetsBindingObserver {
  final PermissionService _permissions = Get.find<PermissionService>();
  NotificationPermissionState? _state;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadState());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_loadState());
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = _state;
    return ProfileSheetScaffold(
      title: 'Notifications',
      subtitle: 'Transfer alerts and permission status',
      child: permissionState == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusCard(state: permissionState),
                const SizedBox(height: 16),
                Text(
                  'UniShare uses notifications for incoming transfer requests and transfer progress updates.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                      ),
                ),
                if (_actionLabel(permissionState) != null) ...[
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isBusy ? null : _handlePrimaryAction,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(_isBusy
                        ? 'Updating...'
                        : _actionLabel(permissionState)!),
                  ),
                ],
              ],
            ),
    );
  }

  Future<void> _handlePrimaryAction() async {
    final permissionState = _state;
    if (permissionState == null) return;

    setState(() => _isBusy = true);
    try {
      if (permissionState == NotificationPermissionState.denied) {
        final granted = await _permissions.requestNotificationPermission();
        if (granted && Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>().refreshToken();
          AppToast.success('Notifications enabled');
        }
      } else if (permissionState ==
          NotificationPermissionState.permanentlyDenied) {
        await _permissions.openSystemSettings();
      }
      await _loadState();
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _loadState() async {
    final permissionState = await _permissions.getNotificationPermissionState();
    if (!mounted) return;
    setState(() => _state = permissionState);
  }

  String? _actionLabel(NotificationPermissionState state) => switch (state) {
        NotificationPermissionState.notRequired ||
        NotificationPermissionState.granted =>
          null,
        NotificationPermissionState.denied => 'Turn On Notifications',
        NotificationPermissionState.permanentlyDenied => 'Open System Settings',
      };
}

class _StatusCard extends StatelessWidget {
  final NotificationPermissionState state;

  const _StatusCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.6);
    final data = _stateData(state);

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
              ],
            ),
          ),
        ],
      ),
    );
  }

  ({Color color, IconData icon, String title, String subtitle}) _stateData(
    NotificationPermissionState state,
  ) =>
      switch (state) {
        NotificationPermissionState.notRequired => (
            color: AppTheme.primaryColor,
            icon: Icons.notifications_active_outlined,
            title: 'No extra permission needed',
            subtitle:
                'This device can show UniShare alerts without a separate notification prompt.',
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
}
