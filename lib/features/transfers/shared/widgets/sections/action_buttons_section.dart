import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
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

  @override
  Widget build(BuildContext context) {
    final showQr = _SecondaryActionCard(
      icon: LucideIcons.qr_code,
      tone: HomeTone.teal,
      label: AppCopy.text('uic4e23f84'),
      subtitle: AppCopy.text('ui2e823442'),
      onTap: () => Zap.toNamed(AppRoutes.showQr),
    );
    final scan = _SecondaryActionCard(
      icon: LucideIcons.scan_line,
      tone: HomeTone.purple,
      label: AppCopy.text('ui334aaf1b'),
      subtitle: AppCopy.text('ui3bc0e3b7'),
      onTap: () => Zap.toNamed(AppRoutes.scanQr),
    );
    // A slim Send files button: the recipient list below is where most
    // sends start, so the button no longer needs a hero card.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SendFilesButton(onTap: _beginSendFlow),
        const SizedBox(height: AppTokens.space12),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: showQr),
              const SizedBox(width: AppTokens.space12),
              Expanded(child: scan),
            ],
          ),
        ),
      ],
    );
  }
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

class _SecondaryActionCard extends StatelessWidget {
  final IconData icon;
  final HomeTone tone;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _SecondaryActionCard({
    required this.icon,
    required this.tone,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppTokens.r20);
    return Material(
      color: AppTokens.cardFor(context),
      shape: RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: AppTokens.signalBlue.withValues(alpha: 0.2),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              HomeIconTile(icon: icon, tone: tone),
              const SizedBox(height: AppTokens.space12),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
