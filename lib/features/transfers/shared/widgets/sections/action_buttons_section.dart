import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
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

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Primary "Send Files" Hero Card
        _HeroSendCard(onTap: _beginSendFlow, isDark: isDark),
        const SizedBox(height: AppTokens.space12),

        // 2. Secondary Quick Actions (Receive & Scan QR)
        Row(
          children: [
            Expanded(
              child: _SecondaryActionCard(
                icon: LucideIcons.arrow_down_left,
                label: AppCopy.text('ui2e823442'),
                subtitle: AppCopy.text('uic4e23f84'),
                accentColor: AppTokens.mutedTextFor(context),
                onTap: () => Zap.toNamed(AppRoutes.showQr),
                isDark: isDark,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: _SecondaryActionCard(
                icon: LucideIcons.qr_code,
                label: AppCopy.text('ui334aaf1b'),
                subtitle: AppCopy.text('ui3bc0e3b7'),
                accentColor: AppTokens.mutedTextFor(context),
                onTap: () => Zap.toNamed(AppRoutes.scanQr),
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroSendCard extends StatelessWidget {
  final VoidCallback onTap;
  final bool isDark;

  const _HeroSendCard({required this.onTap, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.signalBlue.withValues(alpha: isDark ? 0.18 : 0.12),
      borderRadius: BorderRadius.circular(AppTokens.r20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: AppTokens.signalBlue.withValues(alpha: 0.25),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.r20),
            border: Border.all(
              color: AppTokens.signalBlue.withValues(alpha: 0.3),
              width: 1.2,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space16,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTokens.signalBlue,
                  borderRadius: BorderRadius.circular(AppTokens.r14),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.arrow_up_right,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppCopy.text('ui34f48578'),
                      style: AppTokens.titleLg.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppCopy.text('ui4da23db0'),
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTokens.signalBlue,
                size: 22,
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
  final String label;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;
  final bool isDark;

  const _SecondaryActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTokens.cardFor(context),
      borderRadius: BorderRadius.circular(AppTokens.r14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: AppTokens.signalBlue.withValues(alpha: 0.2),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppTokens.r10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: accentColor, size: 18),
              ),
              const SizedBox(width: AppTokens.space8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTokens.textFor(context),
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.label.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
