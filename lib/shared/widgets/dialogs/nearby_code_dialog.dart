import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_verification_code.dart';

/// Asks the sender to compare the Nearby Connections code of a link before
/// any file leaves this device.
///
/// Resolves to true once the sender confirmed and the receiver accepted, to
/// false when the sender cancels, and to null when the receiver declined.
class NearbyCodeDialog extends StatefulWidget {
  const NearbyCodeDialog({
    super.key,
    required this.peerName,
    this.code,
    this.receiverAnswer,
  });

  final String peerName;

  /// The code both devices show, or null when the other device runs a version
  /// that shows none; the dialog then warns instead of asking to compare.
  final String? code;

  /// Whether the receiver accepted the offer. Null when it is never asked
  /// up front, as with those older versions.
  final Future<bool>? receiverAnswer;

  static Future<bool?> show({
    required String peerName,
    String? code,
    Future<bool>? receiverAnswer,
  }) =>
      Zap.dialog<bool>(
        NearbyCodeDialog(
          peerName: peerName,
          code: code,
          receiverAnswer: receiverAnswer,
        ),
        barrierDismissible: false,
      );

  @override
  State<NearbyCodeDialog> createState() => _NearbyCodeDialogState();
}

class _NearbyCodeDialogState extends State<NearbyCodeDialog> {
  bool _confirmed = false;
  bool _accepted = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    final answer = widget.receiverAnswer;
    if (answer == null) {
      _accepted = true;
      return;
    }
    answer.then((accepted) {
      _accepted = accepted;
      if (!accepted) {
        _close(null);
      } else if (_confirmed) {
        _close(true);
      }
    });
  }

  void _close(bool? result) {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop(result);
  }

  void _confirm() {
    if (_accepted) {
      _close(true);
    } else {
      // The code matches; keep the dialog up until the receiver answers.
      setState(() => _confirmed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.code;
    return AppConfirmDialog(
      icon: code == null ? LucideIcons.shield_question_mark : null,
      titleText: code == null ? AppCopy.text('ui478d190e') : null,
      title: code == null
          ? null
          : VerificationDialogTitle(title: AppCopy.text('ui584b2813')),
      contentText: code == null
          ? AppCopy.text('uiNearbyNoCode', [widget.peerName])
          : null,
      content: code == null
          ? null
          : VerificationCodeBody(
              message: AppCopy.text('ui6199fa64', [widget.peerName]),
              code: code,
            ),
      secondaryLabel: AppCopy.text('ui35afca3b'),
      onSecondary: () => _close(false),
      primaryAction: AppButton(
        key: const ValueKey('nearby_code_confirm'),
        label: AppCopy.text(code == null ? 'ui95b82514' : 'uie526e4a9'),
        isLoading: _confirmed,
        onTap: _confirm,
      ),
    );
  }
}
