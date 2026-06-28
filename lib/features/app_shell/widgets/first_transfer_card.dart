import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';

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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTokens.signalAmber.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.rocket,
                  color: AppTokens.signalAmber,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text(
                  'First Transfer',
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            'Complete setup checks, then send your first file in under 30 seconds.',
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.mutedTextFor(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppTokens.space16),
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
    );
  }
}
