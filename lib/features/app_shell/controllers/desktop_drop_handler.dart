import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/system/desktop/desktop_launch_selection.dart';
import 'package:zap/shared/state/zap.dart';

/// Shows a two-button confirmation dialog; false when dismissed or unmounted.
Future<bool> confirmDesktopDialog(
  BuildContext context,
  String title,
  String body,
  String action,
) async {
  if (!context.mounted) return false;
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(body),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(AppCopy.text('ui35afca3b'))),
            FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(action)),
          ],
        ),
      ) ??
      false;
}

/// Turns file paths from the OS (Send To, drag-and-drop) into the current
/// selection and opens the send-target picker.
class DesktopDropHandler {
  DesktopDropHandler(this.context);
  final BuildContext Function() context;

  Future<void> handle(List<String> paths) async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>();
    if (workflow == null) {
      AppToast.error(AppCopy.text('uid36a45c0'));
      return;
    }
    final selection = await DesktopLaunchSelection.fromPaths(paths);
    final files = selection.files;
    if (selection.unreadable.isNotEmpty) {
      AppToast.info(AppCopy.text('ui71ab25f5'));
    }
    if (files.isEmpty) return;
    if (workflow.selectedFiles.isNotEmpty &&
        !await confirmDesktopDialog(context(), AppCopy.text('ui521fb838'),
            AppCopy.text('uif18a56fc'), AppCopy.text('uie4d54f63'))) {
      return;
    }
    workflow.selectedFiles
      ..clear()
      ..addAll(files);
    await workflow.showSendTargetPicker(pickIfEmpty: false);
  }
}
