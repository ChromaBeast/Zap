import 'package:flutter/material.dart';

const accountDeletionConfirmationPhrase = 'DELETE';

bool isAccountDeletionPhraseValid(String value) {
  return value.trim() == accountDeletionConfirmationPhrase;
}

Future<bool> showAccountDeletionConfirmationDialog(
  BuildContext context,
) async {
  final controller = TextEditingController();
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _AccountDeletionConfirmDialog(controller: controller),
  );
  controller.dispose();
  return confirmed == true;
}

class _AccountDeletionConfirmDialog extends StatefulWidget {
  const _AccountDeletionConfirmDialog({required this.controller});

  final TextEditingController controller;

  @override
  State<_AccountDeletionConfirmDialog> createState() =>
      _AccountDeletionConfirmDialogState();
}

class _AccountDeletionConfirmDialogState
    extends State<_AccountDeletionConfirmDialog> {
  bool _canDelete = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncState);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete account permanently?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This permanently removes your account data and cannot be undone.',
          ),
          const SizedBox(height: 12),
          const Text('Type DELETE to confirm.'),
          const SizedBox(height: 8),
          TextField(
            controller: widget.controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Confirmation phrase',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canDelete ? () => Navigator.of(context).pop(true) : null,
          child: const Text('Delete'),
        ),
      ],
    );
  }

  void _syncState() {
    final next = isAccountDeletionPhraseValid(widget.controller.text);
    if (next != _canDelete) {
      setState(() => _canDelete = next);
    }
  }
}
