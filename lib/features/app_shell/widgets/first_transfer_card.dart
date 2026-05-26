import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/surfaces/app_card.dart';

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
    final primaryColor = theme.colorScheme.primary;
    return AppCard(
      child: Container(
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: 0.02),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'First transfer',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Complete setup checks, then send your first file in under 30 seconds.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _startTransfer,
                    icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                    label: const Text('Start Transfer'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Zap.toNamed(AppRoutes.setupChecklist),
                    icon: const Icon(Icons.checklist_rtl_rounded, size: 18),
                    label: const Text('Setup Checklist'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
