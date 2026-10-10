import 'package:zap/l10n/app_copy.dart';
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
        color: AppTokens.cardFor(context),
        border: Border.all(color: AppTokens.borderFor(context)),
        boxShadow: AppTokens.shadowSm,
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
                    color: AppTokens.signalBlue.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.zap,
                    color: AppTokens.signalBlue,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppCopy.text('ui34f48578'),
                        style: AppTokens.titleLg.copyWith(
                          color: AppTokens.textFor(context),
                          fontWeight: FontWeight.w700,
                          letterSpacing: AppTokens.trackingTight,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppCopy.text('uibbd12f21'),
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
              AppCopy.text('uib71d4612'),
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
                    label: AppCopy.text('ui766a583e'),
                    icon: LucideIcons.arrow_right,
                    onTap: _startTransfer,
                    size: AppButtonSize.sm,
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                AppIconButton(
                  icon: LucideIcons.list_checks,
                  tooltip: AppCopy.text('uif629ec3e'),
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
