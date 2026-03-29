import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_service.dart';
import 'package:unishare_app/shared/services/system/permission/service/permission_service.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

part 'notification_settings_sheet_status.dart';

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
        final notificationService = Get.isRegistered<NotificationService>()
            ? Get.find<NotificationService>()
            : null;
        final result =
            await notificationService?.ensureNotificationPermission() ??
                NotificationPermissionState.denied;
        if (result == NotificationPermissionState.granted &&
            Get.isRegistered<NotificationService>()) {
          await Get.find<NotificationService>().refreshToken();
          AppToast.success('Notifications enabled');
        } else {
          AppToast.info(
            'Notifications are still off. You can enable them later in system settings.',
          );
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
