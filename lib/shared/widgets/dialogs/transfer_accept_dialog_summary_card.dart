import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import 'package:zap/core/theme/app_tokens.dart';

/// Sender line plus a blue-tint summary row (folder icon, name · size).
class TransferAcceptSummaryCard extends StatelessWidget {
  const TransferAcceptSummaryCard({
    super.key,
    required this.senderLabel,
    required this.summaryName,
    required this.sizeLabel,
  });

  final String senderLabel;
  final String summaryName;
  final String sizeLabel;

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          senderLabel,
          style: AppTokens.bodyMd.copyWith(
            fontSize: 13,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12,
          ),
          decoration: BoxDecoration(
            color: AppTokens.signalBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AppTokens.r16),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.folder, size: 20, color: accent),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: summaryName),
                    TextSpan(
                      text: ' · $sizeLabel',
                      style: TextStyle(color: AppTokens.mutedTextFor(context)),
                    ),
                  ]),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTokens.textFor(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
