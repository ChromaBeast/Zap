import 'package:zap/shared/utils/locale_format.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/models/history_peer_label.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

/// File name (Title M) over a muted "peer · time" line (13/400).
class HistoryItemText extends StatelessWidget {
  const HistoryItemText({
    super.key,
    required this.item,
    this.peerName,
  });

  final TransferHistoryTableData item;

  /// Resolved peer label; defaults to the stored name with raw ids hidden.
  final String? peerName;

  @override
  Widget build(BuildContext context) {
    final peerName = this.peerName ?? historyPeerLabel(item.userOrDeviceName);
    final direction = AppCopy.text(item.isSender ? 'uie28dfb9f' : 'ui5cf817d2');
    final peerPart = peerName.isNotEmpty
        ? AppCopy.text(
            item.isSender ? 'uiSentToPeer' : 'uiReceivedFromPeer', [peerName])
        : direction;
    final subtitle = '$peerPart · ${historyTimeLabel(item.timestamp)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          item.fileName,
          style: AppTokens.titleMd.copyWith(
            color: AppTokens.textFor(context),
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
            fontSize: 13,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 2,
        ),
      ],
    );
  }
}

/// "10:42" for today and yesterday (the section label carries the day),
/// otherwise a short date.
String historyTimeLabel(DateTime timestamp, {DateTime? now}) {
  final local = timestamp.toLocal();
  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final day = DateTime(local.year, local.month, local.day);
  if (!day.isBefore(today.subtract(const Duration(days: 1)))) {
    return LocaleFormat.time(local);
  }
  return LocaleFormat.monthDay(local);
}

/// Right column: size (12/500 tertiary) above the status pill. The pill
/// shows only when [statusLabel] is set: callers pass it for failed or
/// cancelled transfers, so successful rows leave the name room to breathe.
class HistoryItemTrailing extends StatelessWidget {
  const HistoryItemTrailing({
    super.key,
    required this.sizeBytes,
    required this.statusLabel,
    required this.tone,
  });

  final int sizeBytes;
  final String? statusLabel;
  final HistoryTone tone;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          FileSizeFormatter.format(sizeBytes),
          style: AppTokens.label.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0,
            color: AppTokens.mutedTextFor(context),
            fontFeatures: AppTokens.tabularNums,
          ),
        ),
        if (statusLabel case final label?) ...[
          const SizedBox(height: 6),
          HistoryStatusPill(label: label, tone: tone),
        ],
      ],
    );
  }
}

/// Select-mode check: 22px circle, filled deep blue with a white check.
class HistorySelectCheckbox extends StatelessWidget {
  const HistorySelectCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 1.1,
      child: Checkbox(
        value: value,
        onChanged: (_) => onChanged(),
        shape: const CircleBorder(),
        activeColor: AppTokens.brandFor(context),
        checkColor: Colors.white,
        side: BorderSide(
          color: AppTokens.borderFor(context),
          width: 1.5,
        ),
      ),
    );
  }
}
