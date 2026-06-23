import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
    return ZapCard(
      glow: ZapTokens.signalAmber,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ZapFileGlyph(
                mimeType: 'application/octet-stream',
                size: 42,
                glow: true,
              ),
              const SizedBox(width: ZapTokens.space12),
              Expanded(
                child: Text(
                  'First transfer',
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: ZapTokens.space8),
          Text(
            'Complete setup checks, then send your first file in under 30 seconds.',
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space16),
          Wrap(
            spacing: ZapTokens.space8,
            runSpacing: ZapTokens.space8,
            children: [
              ZapButton(
                label: 'Start Transfer',
                icon: LucideIcons.rocket,
                onTap: _startTransfer,
                size: ZapButtonSize.sm,
              ),
              ZapButton(
                label: 'Setup Checklist',
                icon: LucideIcons.list_checks,
                variant: ZapButtonVariant.secondary,
                onTap: () => Zap.toNamed(AppRoutes.setupChecklist),
                size: ZapButtonSize.sm,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
