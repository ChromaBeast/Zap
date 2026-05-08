import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';

/// Dialog to edit the user's display name.
class EditNameDialog extends StatefulWidget {
  final String currentName;
  const EditNameDialog({super.key, required this.currentName});

  @override
  State<EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<EditNameDialog> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).colorScheme.onSurface;

    return AppConfirmDialog(
      titleText: 'Edit Name',
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: TextStyle(color: textColor),
        decoration: InputDecoration(
          hintText: 'Your display name',
          prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryColor),
        ),
        onSubmitted: (_) => _save(),
      ),
      secondaryLabel: 'Cancel',
      onSecondary: () => AppResources.back(),
      primaryAction: AppSignalBuilder(() {
        final c = AppResources.find<ProfileFeatureState>();
        return ElevatedButton(
          onPressed: c.isUpdatingName.value ? null : _save,
          child: c.isUpdatingName.value
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Text('Save'),
        );
      }),
    );
  }

  void _save() {
    AppResources.find<ProfileFeatureState>().updateDisplayName(_ctrl.text);
    AppResources.back();
  }
}
