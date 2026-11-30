import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/l10n/app_copy.dart';

/// Desktop select mode: centred summary with wrapped bulk actions in place
/// of the file details pane.
class HistoryBulkSummary extends StatelessWidget {
  const HistoryBulkSummary({
    super.key,
    required this.count,
    required this.onResend,
    required this.onRemove,
    required this.onDelete,
  });

  final int count;
  final VoidCallback onResend;
  final VoidCallback onRemove;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final enabled = count > 0;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.space32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: HistoryTone.info.tint(context),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.list_checks,
                  size: 30,
                  color: AppTokens.accentFor(context),
                ),
              ),
              const SizedBox(height: AppTokens.space20),
              Text(
                AppCopy.text('ui3826ddde', [count.toString()]),
                textAlign: TextAlign.center,
                style: AppTokens.displayMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              const SizedBox(height: AppTokens.space24),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppTokens.space8,
                runSpacing: AppTokens.space8,
                children: [
                  AppButton(
                    label: AppCopy.text('ui121c8c1e'),
                    icon: LucideIcons.rotate_cw,
                    variant: AppButtonVariant.secondary,
                    compact: true,
                    onTap: enabled ? onResend : null,
                  ),
                  AppButton(
                    label: AppCopy.text('ui5f9ef9c3'),
                    icon: LucideIcons.archive,
                    variant: AppButtonVariant.secondary,
                    compact: true,
                    onTap: enabled ? onRemove : null,
                  ),
                  AppButton(
                    label: AppCopy.text('ui5797ea6a'),
                    icon: LucideIcons.trash,
                    variant: AppButtonVariant.destructive,
                    compact: true,
                    onTap: enabled ? onDelete : null,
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
