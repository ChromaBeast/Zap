import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/profile/widgets/settings/connection_settings_tile.dart';
import 'package:zap/features/profile/widgets/settings/notifications_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class TransfersSettingsCard extends ConsumerStatefulWidget {
  const TransfersSettingsCard({super.key});

  @override
  ConsumerState<TransfersSettingsCard> createState() =>
      _TransfersSettingsCardState();
}

class _TransfersSettingsCardState extends ConsumerState<TransfersSettingsCard> {
  late final ReceivePreferencesService _receivePreferences;
  String? _directory;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _receivePreferences = ref.read(receivePreferencesServiceProvider);
    _directory = _receivePreferences.defaultDirectory;
    if (!PlatformDetector.isWeb &&
        (_directory == null || _directory!.isEmpty)) {
      _receivePreferences.initialDirectory().then((value) {
        if (mounted) setState(() => _directory = value);
      });
    }
  }

  bool get _supportsDirectoryPicker =>
      !kIsWeb &&
      (PlatformDetector.isWindows ||
          PlatformDetector.isMacOS ||
          PlatformDetector.isLinux);

  /// Android and iOS both manage the destination for the app; the row shows
  /// an explanatory subtitle instead of a dead Change button.
  bool get _isManagedSave =>
      !kIsWeb && (PlatformDetector.isAndroid || PlatformDetector.isIOS);

  String get _managedSubtitle => PlatformDetector.isIOS
      ? AppCopy.text('uiSaveFolderIos')
      : AppCopy.text('uiSaveFolderAndroid');

  Future<void> _pickDirectory() async {
    if (!_supportsDirectoryPicker || _isPicking) return;
    setState(() => _isPicking = true);
    try {
      // dart:io needs a path; pickDirectory() returns a content:// Uri on Android.
      // ignore: deprecated_member_use
      final path = await FilePicker.getDirectoryPath(
        dialogTitle: AppCopy.text('uiChooseDefaultReceiveFolder'),
        initialDirectory: _directory,
      );
      if (path != null && path.isNotEmpty) {
        setState(() => _directory = path);
        _receivePreferences.updateDefaults(destinationDirectory: path);
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final policy = _receivePreferences.duplicatePolicy;
    final autoAccept = _receivePreferences.silentReceiveTrusted ||
        _receivePreferences.trustedFriendCount > 0;
    final managedSave = _isManagedSave || PlatformDetector.isWeb;

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          AppListTile(
            leading: const AppSettingsIconTile(icon: LucideIcons.folder_open),
            title: AppCopy.text('ui9ccbf986'),
            subtitle: PlatformDetector.isWeb
                ? AppCopy.text('uiSaveFolderWeb')
                : managedSave
                    ? _managedSubtitle
                    : (_directory ?? AppCopy.text('uic4e2f181')),
            trailing: managedSave
                ? null
                : AppButton(
                    onTap: _supportsDirectoryPicker ? _pickDirectory : null,
                    label: _isPicking
                        ? AppCopy.text('ui254f60a5')
                        : AppCopy.text('uia1de2fdd'),
                    variant: AppButtonVariant.ghost,
                    size: AppButtonSize.sm,
                  ),
          ),
          if (!PlatformDetector.isWeb) ...[
            const SettingsHairlineDivider(),
            _DuplicateHandlingTile(
              policy: policy,
              receivePreferences: _receivePreferences,
              onChanged: () => setState(() {}),
            ),
          ],
          const SettingsHairlineDivider(inset: false),
          AppSettingsTile.toggle(
            icon: LucideIcons.shield_check,
            title: AppCopy.text('ui509b7286'),
            subtitle: AppCopy.text('uieeb2e737'),
            value: autoAccept,
            onChanged: (val) {
              _receivePreferences.updateDefaults(silentReceiveTrusted: val);
              if (!val) _receivePreferences.clearTrustedFriends();
              setState(() {});
            },
          ),
          const SettingsHairlineDivider(),
          const ConnectionSettingsTile(),
          if (CapabilityDetector.hasNotificationSupport()) ...[
            const SettingsHairlineDivider(),
            const NotificationsSettingsTile(),
          ],
        ],
      ),
    );
  }
}

class _DuplicateHandlingTile extends StatelessWidget {
  const _DuplicateHandlingTile({
    required this.policy,
    required this.receivePreferences,
    required this.onChanged,
  });

  final DuplicateNamePolicy policy;
  final ReceivePreferencesService receivePreferences;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    // The current choice is the subtitle and a menu opens from the row, like
    // Theme and Language, so a phone-width row never squeezes the title.
    return PopupMenuButton<DuplicateNamePolicy>(
      initialValue: policy,
      color: AppTokens.cardFor(context),
      tooltip: AppCopy.text('uie1eb1c2f'),
      onSelected: (newPolicy) {
        receivePreferences.updateDefaults(duplicatePolicy: newPolicy);
        onChanged();
      },
      itemBuilder: (context) => [
        for (final p in DuplicateNamePolicy.values)
          PopupMenuItem(value: p, child: Text(p.label)),
      ],
      child: AppSettingsTile(
        icon: LucideIcons.files,
        title: AppCopy.text('uie1eb1c2f'),
        subtitle: policy.label,
        trailing: const AppSettingsChevron(),
      ),
    );
  }
}
