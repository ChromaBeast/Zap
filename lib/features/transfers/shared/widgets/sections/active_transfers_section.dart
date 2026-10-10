import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/promoted_notifications_banner.dart';
import 'package:zap/features/transfers/shared/widgets/sections/active_transfers_loading_section.dart';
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

    final remote = Zap.maybeFind<RemoteShareWorkflow>();
    final friend = Zap.maybeFind<FriendShareWorkflow>();
    final offline = Zap.maybeFind<OfflineNearbyService>();
    final lan = Zap.maybeFind<LanDirectTransportService>();
    final native = Zap.maybeFind<NearbyNativeTransportService>();

    if (remote == null ||
        friend == null ||
        offline == null ||
        lan == null ||
        native == null) {
      return const Column(
        children: [
          ActiveTransfersLoadingSection(),
          SizedBox(height: AppTokens.space16),
        ],
      );
    }

    return AppSignalBuilder(() {
      final combined = <ActiveTransfer>[
        ...remote.activeRemoteTransfers,
        ...friend.transfers,
        ...lan.activeTransfers,
        ...native.activeTransfers,
        ...offline.activeTransfers,
      ];

      if (combined.isEmpty) return const SizedBox.shrink();

      final ordered = combined.asMap().entries.toList()
        ..sort((a, b) {
          final priority =
              _transferPriority(a.value).compareTo(_transferPriority(b.value));
          return priority == 0 ? a.key.compareTo(b.key) : priority;
        });
      final sorted = ordered.map((entry) => entry.value).toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PromotedNotificationsBanner(),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
            child: Text(
              AppCopy.text('ui58fd874f'),
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _TransferGroupList(
            transfers: sorted,
            compactQueue:
                !appUsesTwoPaneLayout(MediaQuery.sizeOf(context).width),
          ),
          const SizedBox(height: AppTokens.space16),
        ],
      );
    });
  }
}

int _transferPriority(ActiveTransfer transfer) {
  if (transfer.action != null &&
      transfer.actionLabel?.toLowerCase().startsWith('cancel') != true &&
      (transfer.phase == TransferUiPhase.waiting ||
          transfer.phase == TransferUiPhase.failed)) {
    return 0;
  }
  switch (transfer.phase) {
    case TransferUiPhase.transferring:
      return 1;
    case TransferUiPhase.verifying:
      return 2;
    case TransferUiPhase.preparing:
      return 3;
    case TransferUiPhase.waiting:
      return 4;
    case TransferUiPhase.failed:
      return 5;
    case TransferUiPhase.completed:
    case TransferUiPhase.cancelled:
      return 6;
  }
}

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
          separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
          itemBuilder: (context, index) {
            final transfer = transfers[index];
            return AppEntranceStagger(
              key: ValueKey('stagger_${transfer.id}'),
              delay: AppMotion.staggerFor(
                context,
                Duration(milliseconds: 60 * index),
              ),
              child: compactQueue && index > 0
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
        'Queue #${transfer.queuePosition}',
      if (transfer.progress > 0) '$percent%',
      if (action != null && !action.toLowerCase().startsWith('cancel')) action,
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
