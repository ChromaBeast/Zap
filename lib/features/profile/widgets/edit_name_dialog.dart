import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';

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
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);

    return AlertDialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Edit Name',
        style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
      ),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        style: TextStyle(color: textColor),
        decoration: const InputDecoration(
          hintText: 'Your display name',
          prefixIcon: Icon(Icons.person_outline, color: AppTheme.primaryColor),
        ),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Cancel', style: TextStyle(color: subtitleColor)),
        ),
        Obx(() {
          final c = Get.find<ProfileController>();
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
      ],
    );
  }

  void _save() {
    Get.find<ProfileController>().updateDisplayName(_ctrl.text);
    Get.back();
  }
}
