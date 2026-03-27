import 'dart:io' show Platform;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/sharing/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/profile/widgets/sheets/profile_sheet_scaffold.dart';

class ReceiveDefaultsSheet extends StatefulWidget {
  const ReceiveDefaultsSheet({super.key});

  static void show() {
    Get.bottomSheet(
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
  String? _directory;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _preferences = Get.find<ReceivePreferencesService>();
    _duplicatePolicy = _preferences.duplicatePolicy;
    _autoOpenOnReceive = _preferences.autoOpenOnReceive;
    _directory = _preferences.defaultDirectory;
    if (_directory == null || _directory!.isEmpty) {
      _preferences.initialDirectory().then((value) {
        if (!mounted) return;
        setState(() => _directory = value);
      });
    }
  }

  bool get _supportsDirectoryPicker {
    if (kIsWeb) return false;
    return Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  }

  Future<void> _pickDirectory() async {
    if (!_supportsDirectoryPicker || _isPicking) return;
    setState(() => _isPicking = true);
    try {
      final path = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Choose default receive folder',
        initialDirectory: _directory,
      );
      if (!mounted || path == null || path.isEmpty) return;
      setState(() => _directory = path);
      _save();
    } catch (error) {
      AppToast.error('Could not choose folder', detail: error.toString());
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _save() {
    _preferences.updateDefaults(
      destinationDirectory: _directory,
      duplicatePolicy: _duplicatePolicy,
      autoOpenOnReceive: _autoOpenOnReceive,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProfileSheetScaffold(
      title: 'Receive Defaults',
      subtitle: 'Choose how trusted incoming files should be saved.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          SwitchListTile.adaptive(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
              ),
            ),
            title: const Text(
              'Auto-open after receive',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'Open saved files automatically when the platform supports it.',
            ),
            value: _autoOpenOnReceive,
            onChanged: (value) {
              setState(() => _autoOpenOnReceive = value);
              _save();
            },
          ),
          if (!_supportsDirectoryPicker) ...[
            const SizedBox(height: 12),
            Text(
              'Folder changes are available on desktop builds. Mobile will continue using the app\'s default UniShare folder.',
              style: Get.textTheme.bodySmall?.copyWith(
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

class _SettingCard extends StatelessWidget {
  const _SettingCard({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.66),
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }
}
