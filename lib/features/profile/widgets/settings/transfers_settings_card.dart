import 'dart:io' show Platform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

class TransfersSettingsCard extends ConsumerStatefulWidget {
  const TransfersSettingsCard({super.key});

  @override
  ConsumerState<TransfersSettingsCard> createState() => _TransfersSettingsCardState();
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
    if (_directory == null || _directory!.isEmpty) {
      _receivePreferences.initialDirectory().then((value) {
        if (mounted) setState(() => _directory = value);
      });
    }
  }

  bool get _supportsDirectoryPicker =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// Android and iOS both manage the destination for the app; the row shows
  /// an explanatory subtitle instead of a dead Change button.
  bool get _isManagedSave =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  String get _managedSubtitle => Platform.isIOS
      ? 'Saving to the app documents folder (managed by iOS)'
      : 'Saving to Downloads/Zap (managed by Android)';

  Future<void> _pickDirectory() async {
    if (!_supportsDirectoryPicker || _isPicking) return;
    setState(() => _isPicking = true);
    try {
      final path = await FilePicker.getDirectoryPath(
        dialogTitle: 'Choose default receive folder',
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
    final autoAccept = _receivePreferences.silentReceiveTrusted;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final managedSave = _isManagedSave;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppListTile(
            leading: const Icon(Icons.folder_open_rounded, color: AppTokens.signalBlue),
            title: 'Default Save Location',
            subtitle: managedSave
                ? _managedSubtitle
                : (_directory ?? 'Loading...'),
            trailing: managedSave
                ? null
                : TextButton(
                    onPressed: _supportsDirectoryPicker ? _pickDirectory : null,
                    child: Text(_isPicking ? 'Choosing...' : 'Change'),
                  ),
          ),
          const _HairlineDivider(),
          AppListTile(
            leading: const Icon(Icons.file_copy_rounded, color: AppTokens.signalBlue),
            title: 'Duplicate Handling',
            subtitle: 'Action on existing files',
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<DuplicateNamePolicy>(
                value: policy,
                dropdownColor: AppTokens.cardFor(context),
                style: AppTokens.bodyMd.copyWith(color: AppTokens.textFor(context)),
                items: DuplicateNamePolicy.values.map((p) {
                  return DropdownMenuItem(value: p, child: Text(p.label));
                }).toList(),
                onChanged: (newPolicy) {
                  if (newPolicy != null) {
                    _receivePreferences.updateDefaults(duplicatePolicy: newPolicy);
                    setState(() {});
                  }
                },
              ),
            ),
          ),
          const _HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space12,
            ),
            child: AppToggle(
              value: autoAccept,
              onChanged: (val) {
                _receivePreferences.updateDefaults(silentReceiveTrusted: val);
                setState(() {});
              },
              label: 'Auto-accept from Friends',
              subtitle: 'Skip dialog for trusted friends',
            ),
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
