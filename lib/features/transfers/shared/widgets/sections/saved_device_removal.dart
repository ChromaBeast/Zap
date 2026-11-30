import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';

Future<void> confirmSavedDeviceRemoval(
  BuildContext context, {
  required DeviceModel device,
  required Future<bool> Function() remove,
}) async {
  final locale = MaterialLocalizations.of(context);
  final lastSeen = device.lastSeen.toLocal();
  final lastActive = '${locale.formatMediumDate(lastSeen)} '
      '${locale.formatTimeOfDay(TimeOfDay.fromDateTime(lastSeen))}';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AppConfirmDialog(
      titleText: 'Remove saved device?',
      contentText: 'Remove “${device.name}” from your device list? '
          'It will appear again if you open Zap on that device.\n\n'
          'Last active: $lastActive',
      primaryLabel: 'Remove',
      primaryDestructive: true,
      onPrimary: () => Navigator.of(dialogContext).pop(true),
      secondaryLabel: 'Cancel',
      onSecondary: () => Navigator.of(dialogContext).pop(false),
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final removed = await remove();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(removed
        ? 'Saved device removed'
        : 'Could not remove device. Please try again.'),
  ));
}
