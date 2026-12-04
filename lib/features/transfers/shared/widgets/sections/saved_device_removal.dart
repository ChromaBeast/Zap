import 'package:zap/l10n/app_copy.dart';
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
      titleText: AppCopy.text('uiRemoveSavedDeviceTitle'),
      contentText:
          AppCopy.text('uiRemoveSavedDeviceBody', [device.name, lastActive]),
      primaryLabel: AppCopy.text('ui21a5901d'),
      primaryDestructive: true,
      onPrimary: () => Navigator.of(dialogContext).pop(true),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => Navigator.of(dialogContext).pop(false),
    ),
  );
  if (confirmed != true || !context.mounted) return;
  final removed = await remove();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(AppCopy.text(
        removed ? 'uiSavedDeviceRemoved' : 'uiRemoveDeviceFailed')),
  ));
}
