import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

class ActionButtonsSection extends StatelessWidget {
  const ActionButtonsSection({super.key});

  Future<void> _beginSendFlow() async {
    final controller = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ActionButtonsSection._beginSendFlow',
    );
    if (controller == null) return;
    await controller.beginUnifiedSendFlow();
  }

  // A slim Send files button: the recipient list below is where most
  // sends start. Show QR and Scan QR live only in the nav bar's Share menu.
  @override
  Widget build(BuildContext context) => _SendFilesButton(onTap: _beginSendFlow);
}

/// Full-width, 52px brand bar: icon and "Send files".
class _SendFilesButton extends StatelessWidget {
  const _SendFilesButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.brandFill,
      borderRadius: BorderRadius.circular(AppTokens.r16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: Colors.white.withValues(alpha: 0.12),
        child: SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.send, color: Colors.white, size: 20),
              const SizedBox(width: AppTokens.space8),
              Text(
                AppCopy.text('ui34f48578'), // Send files
                style: AppTokens.titleMd.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
