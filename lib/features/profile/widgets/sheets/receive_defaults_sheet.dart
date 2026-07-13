import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

part 'receive_defaults_sheet_cards.dart';

class ReceiveDefaultsSheet extends StatefulWidget {
  const ReceiveDefaultsSheet({super.key});

  static void show() {
    Zap.bottomSheet(
      const ReceiveDefaultsSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  State<ReceiveDefaultsSheet> createState() => _ReceiveDefaultsSheetState();
}

class _ReceiveDefaultsSheetState extends State<ReceiveDefaultsSheet> {
  late final ReceivePreferencesService _preferences;
  late DuplicateNamePolicy _duplicatePolicy;
  late bool _autoOpenOnReceive;
  late bool _autoAcceptSameAccount;
  late bool _silentReceiveTrusted;
  late bool _quickAccept;
  String? _directory;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _preferences = Zap.find<ReceivePreferencesService>();
    _duplicatePolicy = _preferences.duplicatePolicy;
    _autoOpenOnReceive = _preferences.autoOpenOnReceive;
    _autoAcceptSameAccount = _preferences.autoAcceptSameAccount;
    _silentReceiveTrusted = _preferences.silentReceiveTrusted;
    _quickAccept = _preferences.quickAccept;
    _directory = _preferences.defaultDirectory;
    if (_directory == null || _directory!.isEmpty) {
      _preferences.initialDirectory().then((value) {
        if (!mounted) return;
        setState(() => _directory = value);
      });
    }
  }

  Future<void> _pickDirectory() async {
    if (!_supportsDirectoryPicker || _isPicking) return;
    setState(() => _isPicking = true);
    try {
      final path = await FilePicker.getDirectoryPath(
        dialogTitle: 'Choose default receive folder',
        initialDirectory: _directory,
      );
      if (!mounted || path == null || path.isEmpty) return;
      setState(() => _directory = path);
      _save();
    } catch (error) {
      ErrorFeedbackMapper.showToast(
        error,
        fallbackTitle: 'Could not choose folder',
        fallbackDetail: 'Check folder access and try again.',
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _save() {
    _preferences.updateDefaults(
      destinationDirectory: _directory,
      duplicatePolicy: _duplicatePolicy,
      autoOpenOnReceive: _autoOpenOnReceive,
      autoAcceptSameAccount: _autoAcceptSameAccount,
      silentReceiveTrusted: _silentReceiveTrusted,
      quickAccept: _quickAccept,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSheetScaffold(
      title: 'Receive Defaults',
      subtitle: 'Choose how trusted incoming files should be saved.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SettingCard(
            title: 'Default save folder',
            subtitle: _directory ?? 'Loading...',
            trailing: FilledButton.tonal(
              onPressed: _supportsDirectoryPicker ? _pickDirectory : null,
              child: Text(_isPicking ? 'Choosing...' : 'Change'),
            ),
          ),
          const SizedBox(height: 12),
          _SettingCard(
            title: 'Duplicate file behavior',
            subtitle: 'Choose what happens when a file already exists.',
            trailing: DropdownButtonHideUnderline(
              child: DropdownButton<DuplicateNamePolicy>(
                value: _duplicatePolicy,
                items: DuplicateNamePolicy.values
                    .map(
                      (policy) => DropdownMenuItem(
                        value: policy,
                        child: Text(policy.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (policy) {
                  if (policy == null) return;
                  setState(() => _duplicatePolicy = policy);
                  _save();
                },
              ),
            ),
          ),
          const SizedBox(height: 12),
          _ReceiveToggleCard(
            title: 'Auto-accept your devices',
            subtitle:
                'Skip the receive dialog for transfers from devices signed into your account.',
            value: _autoAcceptSameAccount,
            thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
              WidgetState.selected: Icon(Icons.devices_rounded),
              WidgetState.any: Icon(Icons.devices_outlined),
            }),
            onChanged: (value) {
              setState(() => _autoAcceptSameAccount = value);
              _save();
            },
          ),
          const SizedBox(height: 12),
          _ReceiveToggleCard(
            title: 'Quick Accept',
            subtitle:
                'Skip the folder and settings prompt and immediately accept transfers using your defaults.',
            value: _quickAccept,
            thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
              WidgetState.selected: Icon(Icons.flash_on_rounded),
              WidgetState.any: Icon(Icons.flash_off_rounded),
            }),
            onChanged: (value) {
              setState(() => _quickAccept = value);
              _save();
            },
          ),
          const SizedBox(height: 12),
          _ReceiveToggleCard(
            title: 'Silent receive from trusted friends',
            subtitle: _preferences.trustedFriendCount == 0
                ? 'Trusted friends can be added from the receive dialog.'
                : '${_preferences.trustedFriendCount} trusted friend(s) will skip the receive dialog.',
            value: _silentReceiveTrusted,
            thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
              WidgetState.selected: Icon(Icons.verified_rounded),
              WidgetState.any: Icon(Icons.close_rounded),
            }),
            onChanged: (value) {
              setState(() => _silentReceiveTrusted = value);
              _save();
            },
          ),
          const SizedBox(height: 12),
          _SettingCard(
            title: 'Trusted friends',
            subtitle: _preferences.trustedFriendCount == 0
                ? 'No friends are marked for silent receive yet.'
                : '${_preferences.trustedFriendCount} friend(s) are marked for silent receive.',
            trailing: FilledButton.tonal(
              onPressed: _preferences.trustedFriendCount == 0
                  ? null
                  : () {
                      setState(() {
                        _preferences.clearTrustedFriends();
                      });
                    },
              child: const Text('Clear'),
            ),
          ),
          const SizedBox(height: 12),
          _ReceiveToggleCard(
            title: 'Auto-open after receive',
            subtitle:
                'Open saved files automatically when the platform supports it.',
            value: _autoOpenOnReceive,
            thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
              WidgetState.selected: Icon(Icons.folder_open_rounded),
              WidgetState.any: Icon(Icons.folder_rounded),
            }),
            onChanged: (value) {
              setState(() => _autoOpenOnReceive = value);
              _save();
            },
          ),
          if (!_supportsDirectoryPicker) ...[
            const SizedBox(height: 12),
            Text(
              'Folder changes are available on desktop builds. Mobile will continue using the app\'s default Zap folder.',
              style: Zap.textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.62),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
