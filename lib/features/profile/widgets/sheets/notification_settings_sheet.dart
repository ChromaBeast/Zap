import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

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
  final NotificationService _notifications = Get.find<NotificationService>();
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
    setState(() {
      _state = permissionState;
      _preferences = _notifications.notificationPreferences;
      _quietStartController.text = _preferences?.quietHoursStart ?? '';
      _quietEndController.text = _preferences?.quietHoursEnd ?? '';
    });
  }

  Future<void> _updatePreferences({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? friendOverridesEnabled,
    bool? deviceOverridesEnabled,
    bool clearQuietHours = false,
  }) async {
    final preferences = _preferences;
    if (preferences == null || _isBusy) return;

    setState(() => _isBusy = true);
    try {
      await _notifications.updateNotificationPreferences(
        requestAlertsEnabled: requestAlertsEnabled,
        progressAlertsEnabled: progressAlertsEnabled,
        completionAlertsEnabled: completionAlertsEnabled,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
        friendOverridesEnabled: friendOverridesEnabled,
        deviceOverridesEnabled: deviceOverridesEnabled,
        clearQuietHours: clearQuietHours,
      );
      if (!mounted) return;
      setState(() => _preferences = _notifications.notificationPreferences);
    } catch (e) {
      AppToast.error(
        'Could not save notification preferences',
        detail: e.toString(),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  String? _actionLabel(NotificationPermissionState state) => switch (state) {
        NotificationPermissionState.notRequired ||
        NotificationPermissionState.granted =>
          null,
        NotificationPermissionState.denied => 'Turn On Notifications',
        NotificationPermissionState.permanentlyDenied => 'Open System Settings',
      };

  void _showFriendOverridesSheet(BuildContext context) {
    final service =
        Get.isRegistered<FriendsService>() ? Get.find<FriendsService>() : null;
    final friends =
        service?.friends.toList(growable: false) ?? const <Friend>[];

    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.75),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const Text(
                'Friend Notification Rules',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: friends.isEmpty
                    ? const Center(child: Text('No friends found'))
                    : ListView.separated(
                        itemCount: friends.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final friend = friends[index];
                          return _OverrideEditorTile(
                            title: friend.friendDisplayName.isNotEmpty
                                ? friend.friendDisplayName
                                : friend.friendEmail,
                            subtitle: friend.friendEmail,
                            initial: _notifications
                                .friendOverride(friend.friendUserId),
                            onChanged: (next) =>
                                _notifications.upsertFriendOverride(
                                    friend.friendUserId, next),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showDeviceOverridesSheet(BuildContext context) {
    final service =
        Get.isRegistered<DeviceService>() ? Get.find<DeviceService>() : null;
    final devices =
        service?.myDevices.toList(growable: false) ?? const <DeviceModel>[];

    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: Get.height * 0.75),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const Text(
                'Device Notification Rules',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: devices.isEmpty
                    ? const Center(child: Text('No devices found'))
                    : ListView.separated(
                        itemCount: devices.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          return _OverrideEditorTile(
                            title: device.name,
                            subtitle: device.os,
                            initial: _notifications.deviceOverride(device.id),
                            onChanged: (next) => _notifications
                                .upsertDeviceOverride(device.id, next),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _NotificationPreferenceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget> children;

  const _NotificationPreferenceCard({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor.withValues(alpha: 0.7);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subdued = textColor.withValues(alpha: 0.66);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: TextStyle(
              color: subdued,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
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
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _OverrideEditorTile extends StatefulWidget {
  const _OverrideEditorTile({
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final NotificationPreferenceOverride? initial;
  final ValueChanged<NotificationPreferenceOverride> onChanged;

  @override
  State<_OverrideEditorTile> createState() => _OverrideEditorTileState();
}

class _OverrideEditorTileState extends State<_OverrideEditorTile> {
  bool _request = true;
  bool _progress = true;
  bool _completion = true;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _request = widget.initial?.requestAlertsEnabled ?? true;
    _progress = widget.initial?.progressAlertsEnabled ?? true;
    _completion = widget.initial?.completionAlertsEnabled ?? true;
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      initiallyExpanded: _expanded,
      onExpansionChanged: (value) => setState(() => _expanded = value),
      title: Text(widget.title),
      subtitle: Text(widget.subtitle),
      children: [
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.only(left: 12, right: 8),
          title: const Text('Requests'),
          value: _request,
          onChanged: (value) {
            setState(() => _request = value);
            _emit();
          },
        ),
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.only(left: 12, right: 8),
          title: const Text('Progress'),
          value: _progress,
          onChanged: (value) {
            setState(() => _progress = value);
            _emit();
          },
        ),
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.only(left: 12, right: 8),
          title: const Text('Completion'),
          value: _completion,
          onChanged: (value) {
            setState(() => _completion = value);
            _emit();
          },
        ),
      ],
    );
  }

  void _emit() {
    widget.onChanged(
      NotificationPreferenceOverride(
        requestAlertsEnabled: _request,
        progressAlertsEnabled: _progress,
        completionAlertsEnabled: _completion,
      ),
    );
  }
}
