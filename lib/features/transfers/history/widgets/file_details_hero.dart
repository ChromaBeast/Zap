import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_file_icon.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';

/// File details hero: 56 type tile, Title L name, status + route pills.
class FileDetailsHero extends StatelessWidget {
  const FileDetailsHero({super.key, required this.item, this.metadata});

  final TransferHistoryTableData item;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    final ext = item.fileName.split('.').last.toLowerCase();
    final (fg, bg) = historyFileTone(context, ext, ext == 'pdf');
    final presentation =
        historyStatusPresentationForEntry(item, metadata: metadata);
    final route = metadata?.routeLabel ?? '';

    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: historyCardDecoration(context),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppTokens.r16),
            ),
            child:
                Icon(historyFileTypeIcon(item.fileName), size: 26, color: fg),
          ),
          const SizedBox(width: AppTokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTokens.titleLg.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: AppTokens.space8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    HistoryStatusPill(
                      label: presentation.label,
                      tone: historyToneForColor(presentation.color),
                    ),
                    if (route.isNotEmpty)
                      HistoryStatusPill(label: route, tone: HistoryTone.info),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
