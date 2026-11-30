import 'package:zap/core/theme/app_directional_icons.dart';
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
    return LayoutBuilder(builder: (context, constraints) {
      // Wide panes: hero + both receive cards share one row (desktop Home).
      if (constraints.maxWidth >= 560) {
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: _HeroSendCard(onTap: _beginSendFlow, stacked: true),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(flex: 2, child: showQr),
              const SizedBox(width: AppTokens.space12),
              Expanded(flex: 2, child: scan),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeroSendCard(onTap: _beginSendFlow),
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
    });
  }
}

class _HeroSendCard extends StatelessWidget {
  final VoidCallback onTap;
  final bool stacked;

  const _HeroSendCard({required this.onTap, this.stacked = false});

  @override
  Widget build(BuildContext context) {
    final fill = AppTokens.primaryDark;
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(AppTokens.r20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: Colors.white.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: stacked
              ? _stacked()
              : Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(AppTokens.r16),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.send,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            AppCopy.text('ui34f48578'),
                            style:
                                AppTokens.titleLg.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppCopy.text('ui4da23db0'),
                            style: AppTokens.bodyMd.copyWith(
                              color: Colors.white.withValues(alpha: 0.88),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    const Icon(
                      AppDirectionalIcons.arrowRight,
                      color: Colors.white,
                      size: 22,
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

extension on _HeroSendCard {
  Widget _stacked() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppTokens.r16),
            ),
            alignment: Alignment.center,
            child: const Icon(LucideIcons.send, color: Colors.white, size: 24),
          ),
          const SizedBox(height: AppTokens.space24),
          Text(
            AppCopy.text('ui34f48578'),
            style: AppTokens.displayMd.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppTokens.space8),
          Text(
            AppCopy.text('ui4da23db0'),
            style: AppTokens.bodyMd
                .copyWith(color: Colors.white.withValues(alpha: 0.88)),
          ),
        ],
      );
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
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: AppTokens.subtleBorderFor(context)),
      ),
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
