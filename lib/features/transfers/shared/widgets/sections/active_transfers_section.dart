import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'package:zap/features/transfers/shared/widgets/promoted_notifications_banner.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_loading_section.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_notice.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_source.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_summary.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_desktop_split.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ActiveTransfersSection extends StatefulWidget {
  const ActiveTransfersSection({
    super.key,
    this.isLoading = false,
  });

  final bool isLoading;

  @override
  State<ActiveTransfersSection> createState() => _ActiveTransfersSectionState();
}

class _ActiveTransfersSectionState extends State<ActiveTransfersSection> {
  bool _isActivated = false;

  /// Set by See all when the phone list is collapsed to the summary card.
  bool _showAll = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _isActivated = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Column(
        children: [
          ActiveTransfersLoadingSection(),
          SizedBox(height: AppTokens.space16),
        ],
      );
    }
    if (!_isActivated) return const SizedBox.shrink();

    if (!activeTransferSourcesReady()) {
      return const Column(
        children: [
          ActiveTransfersLoadingSection(),
          SizedBox(height: AppTokens.space16),
        ],
      );
    }

    return AppSignalBuilder(() {
      final combined = collectActiveTransfers() ?? const <ActiveTransfer>[];

      if (combined.isEmpty) return const SizedBox.shrink();

      final sorted = orderActiveTransfers(combined);
      final running = sorted.where((t) => !t.phase.isTerminal).length;
      final compactQueue =
          !appUsesTwoPaneLayout(MediaQuery.sizeOf(context).width);
      if (running < _summaryOnlyFrom) _showAll = false;
      // A busy phone Home shows the summary card, not one card per file.
      final collapsed =
          compactQueue && running >= _summaryOnlyFrom && !_showAll;
      final listed = collapsed ? summaryOnlyVisibleTransfers(sorted) : sorted;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PromotedNotificationsBanner(),
          if (AppPlatform.isIOS && running > 0)
            ActiveTransfersNotice(count: running),
          // With two or more running, the summary card is the heading.
          if (running < 2) HomeSectionHeader(title: AppCopy.text('ui9a76fea7')),
          ActiveTransfersSummary(transfers: sorted),
          if (collapsed)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                key: const ValueKey('active_transfers_see_all'),
                onPressed: () => setState(() => _showAll = true),
                child: Text(AppCopy.text('uia475d9f3')),
              ),
            )
          else
            const SizedBox(height: AppTokens.space12),
          if (listed.isNotEmpty)
            _TransferGroupList(transfers: listed, compactQueue: compactQueue),
          const SizedBox(height: AppTokens.space20),
        ],
      );
    });
  }
}

/// Insertion order, except rows waiting on the user rise to the top and
/// finished rows sink. Phase changes while running never move a row, so a
/// card does not jump under the user's finger as it progresses.
@visibleForTesting
List<ActiveTransfer> orderActiveTransfers(List<ActiveTransfer> transfers) {
  final ordered = transfers.asMap().entries.toList()
    ..sort((a, b) {
      final band = _orderBand(a.value).compareTo(_orderBand(b.value));
      return band == 0 ? a.key.compareTo(b.key) : band;
    });
  return [for (final entry in ordered) entry.value];
}

/// Running transfers at which a phone Home shows only the summary card.
const _summaryOnlyFrom = 3;

/// Rows still listed under the summary card while it stands in for the
/// rest: only those waiting on the user (Accept, Retry), so a prompt is
/// never hidden behind See all.
@visibleForTesting
List<ActiveTransfer> summaryOnlyVisibleTransfers(
        List<ActiveTransfer> ordered) =>
    [
      for (final t in ordered)
        if (_orderBand(t) == 0) t
    ];

int _orderBand(ActiveTransfer transfer) {
  final needsUser = transfer.action != null &&
      transfer.actionKind != TransferActionKind.cancel &&
      (transfer.phase == TransferUiPhase.waiting ||
          transfer.phase == TransferUiPhase.failed);
  if (needsUser) return 0;
  return transfer.phase.isTerminal ? 2 : 1;
}

/// Phones show this many transfers as full cards; the rest collapse so a
/// long queue does not push Send files off screen.
const _fullCardsOnPhone = 3;

class _TransferGroupList extends StatelessWidget {
  const _TransferGroupList({
    required this.transfers,
    required this.compactQueue,
  });
  final List<ActiveTransfer> transfers;
  final bool compactQueue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!compactQueue &&
            constraints.maxWidth >= 650 &&
            transfers.length > 1) {
          return ActiveTransfersDesktopSplit(transfers: transfers);
        }
        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: transfers.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppTokens.space12),
          itemBuilder: (context, index) {
            final transfer = transfers[index];
            return AppEntranceStagger(
              key: ValueKey('stagger_${transfer.id}'),
              delay: AppMotion.staggerFor(
                context,
                Duration(milliseconds: 60 * index),
              ),
              child: compactQueue && index >= _fullCardsOnPhone
                  ? _CompactTransferRow(transfer: transfer)
                  : TransferProgressItem(
                      key: ValueKey('item_${transfer.id}'),
                      transfer: transfer,
                    ),
            );
          },
        );
      },
    );
  }
}

class _CompactTransferRow extends StatelessWidget {
  const _CompactTransferRow({required this.transfer});

  final ActiveTransfer transfer;

  @override
  Widget build(BuildContext context) {
    final percent = (transfer.progress * 100).clamp(0, 100).round();
    final action = transfer.actionLabel;
    final details = [
      transfer.phase.label,
      if (transfer.phase == TransferUiPhase.waiting &&
          (transfer.queuePosition ?? 0) > 0)
        AppCopy.text('uiQueuePosition', ['${transfer.queuePosition}']),
      if (transfer.progress > 0) '$percent%',
      if (action != null && transfer.actionKind != TransferActionKind.cancel)
        action,
    ].join(' · ');
    return ExpansionTile(
      key: ValueKey('queue_${transfer.id}'),
      tilePadding: const EdgeInsets.symmetric(horizontal: AppTokens.space12),
      title: Text(
        transfer.fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        details,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      children: [TransferProgressItem(transfer: transfer)],
    );
  }
}
