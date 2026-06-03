import 'dart:io' show Platform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';

class HairlineDivider extends StatelessWidget {
  const HairlineDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
      color: ZapTokens.inkTertiary.withValues(alpha: 0.2),
    );
  }
}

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

    return ZapCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ZapListTile(
            leading: const Icon(Icons.folder_open_rounded, color: ZapTokens.signalBlue),
            title: 'Default Save Location',
            subtitle: _directory ?? 'Loading...',
            trailing: TextButton(
              onPressed: _supportsDirectoryPicker ? _pickDirectory : null,
              child: Text(_isPicking ? 'Choosing...' : 'Change'),
            ),
          ),
          const HairlineDivider(),
          ZapListTile(
            leading: const Icon(Icons.file_copy_rounded, color: ZapTokens.signalBlue),
            title: 'Duplicate Handling',
            subtitle: 'Action on existing files',
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<DuplicateNamePolicy>(
                value: policy,
                dropdownColor: ZapTokens.cardFor(context),
                style: ZapTokens.bodyMd.copyWith(color: ZapTokens.textFor(context)),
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
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space12),
            child: ZapToggle(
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
