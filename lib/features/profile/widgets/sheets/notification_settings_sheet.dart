import 'dart:async';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

part 'notification_settings_sheet_status.dart';
part 'notification_settings_sheet_actions.dart';
part 'notification_settings_sheet_widgets.dart';

class NotificationSettingsSheet extends StatefulWidget {
  const NotificationSettingsSheet({super.key});

  static void show() {
    Zap.bottomSheet(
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
  final PermissionService _permissions = Zap.find<PermissionService>();
  final NotificationService _notifications = Zap.find<NotificationService>();
  NotificationPermissionState? _state;
  NotificationPreferencesSnapshot? _preferences;
  bool _isBusy = false;
  final _quietStartController = TextEditingController();
  final _quietEndController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadState());
  }

  @override
  void dispose() {
    _quietStartController.dispose();
    _quietEndController.dispose();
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
    final preferences = _preferences;
    return ProfileSheetScaffold(
      title: 'Notifications',
      subtitle: 'System permission and in-app alert preferences',
      child: permissionState == null || preferences == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusCard(state: permissionState, preferences: preferences),
                const SizedBox(height: 16),
                Text(
                  'Control the system permission separately from the three alert categories below.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.45,
                      ),
                ),
                const SizedBox(height: 16),
                _NotificationPreferenceCard(
                  title: 'In-app alert preferences',
                  subtitle:
                      'These switches are saved on this device and only change what Zap shows.',
                  children: [
                    _NotificationPreferenceTile(
                      title: 'Incoming transfer requests',
                      subtitle:
                          'Shows an alert when someone wants to send you a file.',
                      value: preferences.requestAlertsEnabled,
                      thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                        WidgetState.selected: Icon(Icons.download_rounded),
                        WidgetState.any: Icon(Icons.close_rounded),
                      }),
                      onChanged: _isBusy
                          ? null
                          : (value) => _updatePreferences(
                                requestAlertsEnabled: value,
                              ),
                    ),
                    const Divider(height: 1),
                    _NotificationPreferenceTile(
                      title: 'Transfer progress',
                      subtitle:
                          'Shows updates while a transfer is in progress.',
                      value: preferences.progressAlertsEnabled,
                      thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                        WidgetState.selected: Icon(Icons.sync_rounded),
                        WidgetState.any: Icon(Icons.close_rounded),
                      }),
                      onChanged: _isBusy
                          ? null
                          : (value) => _updatePreferences(
                                progressAlertsEnabled: value,
                              ),
                    ),
                    const Divider(height: 1),
                    _NotificationPreferenceTile(
                      title: 'Transfer completion',
                      subtitle:
                          'Shows a final alert when the transfer finishes.',
                      value: preferences.completionAlertsEnabled,
                      thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                        WidgetState.selected: Icon(Icons.check_circle_rounded),
                        WidgetState.any: Icon(Icons.close_rounded),
                      }),
                      onChanged: _isBusy
                          ? null
                          : (value) => _updatePreferences(
                                completionAlertsEnabled: value,
                              ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _NotificationPreferenceCard(
                  title: 'Quiet hours',
                  subtitle:
                      'Suppress all notifications during this local time window.',
                  children: [
                    TextField(
                      controller: _quietStartController,
                      decoration: const InputDecoration(
                        labelText: 'Start (HH:mm)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _quietEndController,
                      decoration: const InputDecoration(
                        labelText: 'End (HH:mm)',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isBusy
                                ? null
                                : () =>
                                    _updatePreferences(clearQuietHours: true),
                            child: const Text('Clear quiet hours'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton(
                            onPressed: _isBusy
                                ? null
                                : () => _updatePreferences(
                                      quietHoursStart:
                                          _quietStartController.text.trim(),
                                      quietHoursEnd:
                                          _quietEndController.text.trim(),
                                    ),
                            child: const Text('Save window'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _NotificationPreferenceCard(
                  title: 'Advanced overrides',
                  subtitle:
                      'Enable per-friend or per-device preference overrides.',
                  children: [
                    _NotificationPreferenceTile(
                      title: 'Per-friend overrides',
                      subtitle:
                          'Allow contact-level notification override rules.',
                      value: preferences.friendOverridesEnabled,
                      thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                        WidgetState.selected: Icon(Icons.person_outline_rounded),
                        WidgetState.any: Icon(Icons.close_rounded),
                      }),
                      onChanged: _isBusy
                          ? null
                          : (value) => _updatePreferences(
                                friendOverridesEnabled: value,
                              ),
                    ),
                    if (preferences.friendOverridesEnabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.people_outline_rounded),
                        title: const Text('Manage friend rules'),
                        subtitle: Text(
                          '${preferences.friendOverrides.length} configured',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _isBusy
                            ? null
                            : () => _showFriendOverridesSheet(context),
                      ),
                    ],
                    const Divider(height: 1),
                    _NotificationPreferenceTile(
                      title: 'Per-device overrides',
                      subtitle:
                          'Allow target-device specific notification rules.',
                      value: preferences.deviceOverridesEnabled,
                      thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                        WidgetState.selected: Icon(Icons.devices_rounded),
                        WidgetState.any: Icon(Icons.close_rounded),
                      }),
                      onChanged: _isBusy
                          ? null
                          : (value) => _updatePreferences(
                                deviceOverridesEnabled: value,
                              ),
                    ),
                    if (preferences.deviceOverridesEnabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.devices_outlined),
                        title: const Text('Manage device rules'),
                        subtitle: Text(
                          '${preferences.deviceOverrides.length} configured',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _isBusy
                            ? null
                            : () => _showDeviceOverridesSheet(context),
                      ),
                    ],
                  ],
                ),
                if (permissionState == NotificationPermissionState.denied ||
                    permissionState ==
                        NotificationPermissionState.permanentlyDenied) ...[
                  const SizedBox(height: 16),
                  Text(
                    'System notifications are currently blocked, so these preferences will apply once permission is restored.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.45,
                        ),
                  ),
                ],
                if (_actionLabel(permissionState) != null) ...[
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _isBusy ? null : _handlePrimaryAction,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                    child: Text(_isBusy
                        ? 'Updatingâ¦'
                        : _actionLabel(permissionState)!),
                  ),
                ],
              ],
            ),
    );
  }
}
