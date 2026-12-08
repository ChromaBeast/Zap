import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/core/widgets/app_sheet_header.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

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
      title: AppCopy.text('ui381d190f'),
      subtitle: AppCopy.text('uibe88f667'),
      child: permissionState == null || preferences == null
          ? const Center(child: AppProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusCard(state: permissionState, preferences: preferences),
                const SizedBox(height: 16),
                Text(
                  AppCopy.text('uif9528907'),
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
                const SizedBox(height: 16),
                _InAppAlertsCard(
                  preferences: preferences,
                  isBusy: _isBusy,
                  updatePreferences: _updatePreferences,
                ),
                const SizedBox(height: 16),
                _QuietHoursCard(
                  preferences: preferences,
                  quietStartController: _quietStartController,
                  quietEndController: _quietEndController,
                  isBusy: _isBusy,
                  updatePreferences: _updatePreferences,
                ),
                const SizedBox(height: 16),
                _AdvancedOverridesCard(
                  preferences: preferences,
                  isBusy: _isBusy,
                  updatePreferences: _updatePreferences,
                  showFriendOverridesSheet: _showFriendOverridesSheet,
                  showDeviceOverridesSheet: _showDeviceOverridesSheet,
                ),
                if (permissionState == NotificationPermissionState.denied ||
                    permissionState ==
                        NotificationPermissionState.permanentlyDenied) ...[
                  const SizedBox(height: 16),
                  Text(
                    AppCopy.text('ui97c1cc57'),
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
                if (_actionLabel(permissionState) != null) ...[
                  const SizedBox(height: 20),
                  AppButton(
                      onTap: _isBusy ? null : _handlePrimaryAction,
                      label: _actionLabel(permissionState)!,
                      isLoading: _isBusy,
                      fullWidth: true),
                ],
              ],
            ),
    );
  }
}

class _InAppAlertsCard extends StatelessWidget {
  const _InAppAlertsCard({
    required this.preferences,
    required this.isBusy,
    required this.updatePreferences,
  });

  final NotificationPreferencesSnapshot preferences;
  final bool isBusy;
  final Future<void> Function(
      {bool clearQuietHours,
      bool? completionAlertsEnabled,
      bool? deviceOverridesEnabled,
      bool? friendOverridesEnabled,
      bool? progressAlertsEnabled,
      String? quietHoursEnd,
      String? quietHoursStart,
      bool? requestAlertsEnabled}) updatePreferences;

  @override
  Widget build(BuildContext context) {
    return _NotificationPreferenceCard(
      title: AppCopy.text('ui66fb0320'),
      subtitle: AppCopy.text('uic663e65c'),
      children: [
        _NotificationPreferenceTile(
          title: AppCopy.text('uie1ff4a96'),
          subtitle: AppCopy.text('ui87ace084'),
          value: preferences.requestAlertsEnabled,
          thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
            WidgetState.selected: Icon(Icons.download_rounded),
            WidgetState.any: Icon(Icons.close_rounded),
          }),
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(
                    requestAlertsEnabled: value,
                  ),
        ),
        Container(height: 1, color: AppTokens.subtleBorderFor(context)),
        _NotificationPreferenceTile(
          title: AppCopy.text('ui84605b6d'),
          subtitle: AppCopy.text('ui5d8a3798'),
          value: preferences.progressAlertsEnabled,
          thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
            WidgetState.selected: Icon(Icons.sync_rounded),
            WidgetState.any: Icon(Icons.close_rounded),
          }),
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(
                    progressAlertsEnabled: value,
                  ),
        ),
        Container(height: 1, color: AppTokens.subtleBorderFor(context)),
        _NotificationPreferenceTile(
          title: AppCopy.text('ui970e09a8'),
          subtitle: AppCopy.text('uibd5cf30d'),
          value: preferences.completionAlertsEnabled,
          thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
            WidgetState.selected: Icon(Icons.check_circle_rounded),
            WidgetState.any: Icon(Icons.close_rounded),
          }),
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(
                    completionAlertsEnabled: value,
                  ),
        ),
      ],
    );
  }
}

class _QuietHoursCard extends StatelessWidget {
  const _QuietHoursCard({
    required this.preferences,
    required this.quietStartController,
    required this.quietEndController,
    required this.isBusy,
    required this.updatePreferences,
  });

  final NotificationPreferencesSnapshot preferences;
  final TextEditingController quietStartController;
  final TextEditingController quietEndController;
  final bool isBusy;
  final Future<void> Function(
      {bool clearQuietHours,
      bool? completionAlertsEnabled,
      bool? deviceOverridesEnabled,
      bool? friendOverridesEnabled,
      bool? progressAlertsEnabled,
      String? quietHoursEnd,
      String? quietHoursStart,
      bool? requestAlertsEnabled}) updatePreferences;

  @override
  Widget build(BuildContext context) {
    return _NotificationPreferenceCard(
      title: AppCopy.text('ui721abce4'),
      subtitle: AppCopy.text('ui9eedccd0'),
      children: [
        TextField(
          controller: quietStartController,
          decoration: InputDecoration(
            labelText: AppCopy.text('uia5605bc0'),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: quietEndController,
          decoration: InputDecoration(
            labelText: AppCopy.text('uid596144d'),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: AppButton(
                onTap: isBusy
                    ? null
                    : () => updatePreferences(clearQuietHours: true),
                label: AppCopy.text('uic08934ed'),
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.sm,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: AppButton(
                onTap: isBusy
                    ? null
                    : () => updatePreferences(
                          quietHoursStart: quietStartController.text.trim(),
                          quietHoursEnd: quietEndController.text.trim(),
                        ),
                label: AppCopy.text('uia61b1804'),
                variant: AppButtonVariant.primary,
                size: AppButtonSize.sm,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AdvancedOverridesCard extends StatelessWidget {
  const _AdvancedOverridesCard({
    required this.preferences,
    required this.isBusy,
    required this.updatePreferences,
    required this.showFriendOverridesSheet,
    required this.showDeviceOverridesSheet,
  });

  final NotificationPreferencesSnapshot preferences;
  final bool isBusy;
  final Future<void> Function(
      {bool clearQuietHours,
      bool? completionAlertsEnabled,
      bool? deviceOverridesEnabled,
      bool? friendOverridesEnabled,
      bool? progressAlertsEnabled,
      String? quietHoursEnd,
      String? quietHoursStart,
      bool? requestAlertsEnabled}) updatePreferences;
  final void Function(BuildContext) showFriendOverridesSheet;
  final void Function(BuildContext) showDeviceOverridesSheet;

  @override
  Widget build(BuildContext context) {
    return _NotificationPreferenceCard(
      title: AppCopy.text('ui79d57a06'),
      subtitle: AppCopy.text('uiea0dd92d'),
      children: [
        _NotificationPreferenceTile(
          title: AppCopy.text('ui2eed3132'),
          subtitle: AppCopy.text('ui99605347'),
          value: preferences.friendOverridesEnabled,
          thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
            WidgetState.selected: Icon(Icons.person_outline_rounded),
            WidgetState.any: Icon(Icons.close_rounded),
          }),
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(
                    friendOverridesEnabled: value,
                  ),
        ),
        if (preferences.friendOverridesEnabled) ...[
          Container(height: 1, color: AppTokens.subtleBorderFor(context)),
          AppListTile(
            leading: const Icon(Icons.people_outline_rounded),
            title: AppCopy.text('ui25d3a27d'),
            subtitle: AppCopy.text('ui8d39bbdf',
                [(preferences.friendOverrides.length).toString()]),
            trailing: const AppSettingsChevron(),
            onTap: isBusy ? null : () => showFriendOverridesSheet(context),
          ),
        ],
        Container(height: 1, color: AppTokens.subtleBorderFor(context)),
        _NotificationPreferenceTile(
          title: AppCopy.text('ui5c7cd9d8'),
          subtitle: AppCopy.text('ui3e9afb6a'),
          value: preferences.deviceOverridesEnabled,
          thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
            WidgetState.selected: Icon(Icons.devices_rounded),
            WidgetState.any: Icon(Icons.close_rounded),
          }),
          onChanged: isBusy
              ? null
              : (value) => updatePreferences(
                    deviceOverridesEnabled: value,
                  ),
        ),
        if (preferences.deviceOverridesEnabled) ...[
          Container(height: 1, color: AppTokens.subtleBorderFor(context)),
          AppListTile(
            leading: const AppSettingsIconTile(icon: Icons.devices_outlined),
            title: AppCopy.text('ui97aa1d3'),
            subtitle: AppCopy.text('ui8d39bbdf',
                [(preferences.deviceOverrides.length).toString()]),
            trailing: const AppSettingsChevron(),
            onTap: isBusy ? null : () => showDeviceOverridesSheet(context),
          ),
        ],
      ],
    );
  }
}
