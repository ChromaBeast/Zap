import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

class FirstTransferCard extends StatelessWidget {
  const FirstTransferCard({super.key});

  Future<void> _startTransfer() async {
    final workflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'FirstTransferCard._startTransfer',
    );
    if (workflow == null) return;
    await workflow.beginUnifiedSendFlow();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.r20),
        gradient: LinearGradient(
          colors: isDark
              ? const [Color(0xFF1E1B4B), Color(0xFF0F172A)]
              : const [Color(0xFFEFF6FF), Color(0xFFF5F3FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: AppTokens.signalBlue.withValues(alpha: isDark ? 0.35 : 0.25),
        ),
        boxShadow: AppTokens.glow(AppTokens.signalBlue, 20),
      ),
      child: AppGlassCard(
        blur: 24,
        opacity: isDark ? 0.30 : 0.50,
        padding: const EdgeInsets.all(AppTokens.space20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: AppTokens.glow(AppTokens.signalAmber, 16),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.rocket,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ready to Zap?',
                        style: AppTokens.titleLg.copyWith(
                          color: AppTokens.textFor(context),
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Instant peer-to-peer file transfer',
                        style: AppTokens.label.copyWith(
                          color: AppTokens.mutedTextFor(context),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space16),
            Text(
              'Complete setup checks, then send your first file in under 30 seconds with zero configuration.',
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.textFor(context).withValues(alpha: 0.85),
                height: 1.45,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: AppTokens.space20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Start Transfer',
                    icon: LucideIcons.arrow_right,
                    onTap: _startTransfer,
                    size: AppButtonSize.sm,
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                AppIconButton(
                  icon: LucideIcons.list_checks,
                  tooltip: 'Setup Checklist',
                  onTap: () => Zap.toNamed(AppRoutes.setupChecklist),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
