import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';

Future<void> confirmBulkAction(
  BuildContext context, {
  required String title,
  required String message,
  required Future<void> Function() action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AppConfirmDialog(
      titleText: title,
      contentText: message,
      primaryLabel: AppCopy.text('uia183c9ef'),
      onPrimary: () => Navigator.of(context).pop(true),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => Navigator.of(context).pop(false),
    ),
  );
  if (confirmed == true) {
    await action();
  }
}

/// Accept all (tonal) and Decline all (text) — Figma Requests header.
class BulkRequestActions extends StatelessWidget {
  const BulkRequestActions({
    super.key,
    required this.onAcceptAll,
    required this.onDeclineAll,
  });

  final VoidCallback onAcceptAll;
  final VoidCallback onDeclineAll;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: AppCopy.text('ui3171a39a'),
      // Wraps so long translations never overflow a phone-width sheet.
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 4,
        runSpacing: 4,
        children: [
          FriendTonalButton(
            label: AppCopy.text('uid0efcbee'),
            onPressed: onAcceptAll,
          ),
          TextButton(
            onPressed: onDeclineAll,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 40),
              fixedSize: const Size.fromHeight(40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              foregroundColor: AppTokens.accentFor(context),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.r12),
              ),
              textStyle: AppTokens.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
            child: Text(AppCopy.text('ui60937e5e')),
          ),
        ],
      ),
    );
  }
}
