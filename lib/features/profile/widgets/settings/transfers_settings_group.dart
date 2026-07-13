import 'dart:io' show Platform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/core/widgets/app_list_tile.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/app/providers/session_providers.dart';

class TransfersSettingsGroup extends ConsumerStatefulWidget {
  const TransfersSettingsGroup({super.key});

  @override
  ConsumerState<TransfersSettingsGroup> createState() =>
      _TransfersSettingsGroupState();
}

class _TransfersSettingsGroupState
    extends ConsumerState<TransfersSettingsGroup> {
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

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppListTile(
            leading: const Icon(Icons.folder_open_rounded,
                color: AppTokens.signalBlue),
            title: 'Default Save Location',
            subtitle: _directory ?? 'Loading...',
            trailing: TextButton(
              onPressed: _supportsDirectoryPicker ? _pickDirectory : null,
              child: Text(_isPicking ? 'Choosing...' : 'Change'),
            ),
          ),
          AppListTile(
            leading: const Icon(
              Icons.verified_user_rounded,
              color: AppTokens.signalGreen,
            ),
            title: 'Auto-accept from Friends',
            subtitle: 'Skip dialog for trusted friends',
            trailing: Switch(
              value: autoAccept,
              thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                WidgetState.selected: Icon(
                  Icons.verified_rounded,
                ),
                WidgetState.any: Icon(
                  Icons.close_rounded,
                ),
              }),
              onChanged: (val) {
                _receivePreferences.updateDefaults(silentReceiveTrusted: val);
                setState(() {});
              },
            ),
          ),
          AppListTile(
            leading: const Icon(Icons.file_copy_rounded,
                color: AppTokens.signalBlue),
            title: 'Duplicate Handling',
            subtitle: 'Action on existing files',
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<DuplicateNamePolicy>(
                value: policy,
                dropdownColor: AppTokens.cardFor(context),
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
                items: DuplicateNamePolicy.values.map((p) {
                  return DropdownMenuItem(
                    value: p,
                    child: Text(p.label),
                  );
                }).toList(),
                onChanged: (newPolicy) {
                  if (newPolicy != null) {
                    _receivePreferences.updateDefaults(
                        duplicatePolicy: newPolicy);
                    setState(() {});
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
