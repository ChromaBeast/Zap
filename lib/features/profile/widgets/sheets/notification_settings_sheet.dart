import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

part 'notification_settings_sheet_status.dart';
part 'notification_settings_sheet_actions.dart';
part 'notification_settings_sheet_widgets.dart';

/// Every notification preference in one place: the system permission, the
/// three alert categories, sound and haptics, and quiet hours.
class NotificationSettingsSheet extends ConsumerStatefulWidget {
  const NotificationSettingsSheet({super.key});

  static Future<void> show() => Zap.bottomSheet<void>(
        const NotificationSettingsSheet(),
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
      );

  @override
  ConsumerState<NotificationSettingsSheet> createState() =>
      _NotificationSettingsSheetState();
}

class _NotificationSettingsSheetState
    extends ConsumerState<NotificationSettingsSheet>
    with WidgetsBindingObserver {
  final PermissionService _permissions = Zap.find<PermissionService>();
  final NotificationService _notifications = Zap.find<NotificationService>();
  NotificationPermissionState? _state;
  NotificationPreferencesSnapshot? _preferences;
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
    final preferences = _preferences;
    final feedback = ref.watch(feedbackSettingsProvider);
    return ProfileSheetScaffold(
      title: AppCopy.text('ui381d190f'),
      child: permissionState == null || preferences == null
          ? const Center(child: AppProgressIndicator())
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusCard(state: permissionState),
                if (_actionLabel(permissionState) case final label?) ...[
                  const SizedBox(height: 12),
                  Text(
                    AppCopy.text('ui97c1cc57'),
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    onTap: _isBusy ? null : _handlePrimaryAction,
                    label: label,
                    isLoading: _isBusy,
                    fullWidth: true,
                  ),
                ],
                const SizedBox(height: 16),
                _AlertsCard(
                  preferences: preferences,
                  feedback: feedback,
                  isBusy: _isBusy,
                  updatePreferences: _updatePreferences,
                  setFeedback: _setFeedback,
                ),
                const SizedBox(height: 16),
                _QuietHoursCard(
                  preferences: preferences,
                  isBusy: _isBusy,
                  onEnabledChanged: _setQuietHoursEnabled,
                  onPickStart: () => _pickQuietTime(start: true),
                  onPickEnd: () => _pickQuietTime(start: false),
                ),
              ],
            ),
    );
  }
}

/// Parses a stored quiet hours value ("HH:mm"); null when unset or invalid.
TimeOfDay? parseQuietHoursTime(String? value) {
  final parts = value?.trim().split(':');
  if (parts == null || parts.length != 2) return null;
  final hour = int.tryParse(parts.first);
  final minute = int.tryParse(parts.last);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return TimeOfDay(hour: hour, minute: minute);
}

/// The stored form of a quiet hours time: "HH:mm".
String encodeQuietHoursTime(TimeOfDay time) =>
    '${time.hour.toString().padLeft(2, '0')}:'
    '${time.minute.toString().padLeft(2, '0')}';

/// A quiet hours time in the user's clock format.
String formatQuietHoursTime(BuildContext context, TimeOfDay time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      time,
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
