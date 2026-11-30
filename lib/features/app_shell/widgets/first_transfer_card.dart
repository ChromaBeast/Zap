import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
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
    final muted = AppTokens.mutedTextFor(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTokens.r20),
        color: AppTokens.cardFor(context),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeIconTile(icon: LucideIcons.zap, size: 48),
          const SizedBox(height: AppTokens.space12),
          Text(
            AppCopy.text('uibbd12f21'),
            style: AppTokens.bodyMd.copyWith(
              color: AppTokens.accentFor(context),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            AppCopy.text('ui34f48578'),
            style: AppTokens.displayMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space12),
          Text(
            AppCopy.text('uib71d4612'),
            style: AppTokens.body.copyWith(color: muted, height: 1.6),
          ),
          const SizedBox(height: AppTokens.space12),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppCopy.text('ui766a583e'),
                  icon: LucideIcons.send,
                  onTap: _startTransfer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  label: AppCopy.text('uif629ec3e'),
                  icon: LucideIcons.list_checks,
                  variant: AppButtonVariant.secondary,
                  onTap: () => Zap.toNamed(AppRoutes.setupChecklist),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
