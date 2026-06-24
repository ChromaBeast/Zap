import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/widgets/promoted_notifications_banner.dart';

part 'active_transfers_section_conveyor.dart';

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
    if (widget.isLoading) return const _LoadingSection();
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
      return const _LoadingSection();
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

      final attentionNeeded = combined
          .where(
            (item) =>
                item.actionLabel != null || item.secondaryActionLabel != null,
          )
          .toList();
      final activeOnly = combined
          .where(
            (item) =>
                item.actionLabel == null && item.secondaryActionLabel == null,
          )
          .toList();
      final activeMovingCount =
          activeOnly.where((item) => !item.phase.isTerminal).length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PromotedNotificationsBanner(),
          ZapSectionHeader(
            title: attentionNeeded.isNotEmpty
                ? 'Needs Attention'
                : 'Active Transfers',
          ),
          const SizedBox(height: ZapTokens.space8),
          if (attentionNeeded.isNotEmpty) ...[
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
              child: Text(
                'Incoming requests, retries, and other decisions require action.',
                style: ZapTokens.bodyMd.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
            ),
            const SizedBox(height: ZapTokens.space16),
            _TransferGroupList(transfers: attentionNeeded),
          ],
          if (attentionNeeded.isNotEmpty && activeOnly.isNotEmpty) ...[
            const SizedBox(height: ZapTokens.space24),
            ZapSectionHeader(
              title: activeMovingCount > 0 ? 'In Progress' : 'Transfers',
            ),
            const SizedBox(height: ZapTokens.space8),
          ],
          if (activeOnly.isNotEmpty) ...[
            if (activeMovingCount > 0) ...[
              _ConveyorBelt(
                transferCount: activeMovingCount,
                attentionCount: attentionNeeded.length,
              ),
              const SizedBox(height: ZapTokens.space12),
            ],
            _TransferGroupList(transfers: activeOnly),
          ],
          const SizedBox(height: ZapTokens.space16),
        ],
      );
    });
  }
}

class _TransferGroupList extends StatelessWidget {
  const _TransferGroupList({required this.transfers});
  final List<ActiveTransfer> transfers;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: transfers.length,
      separatorBuilder: (_, __) => const SizedBox(height: ZapTokens.space8),
      itemBuilder: (context, index) =>
          TransferProgressItem(transfer: transfers[index]),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ZapSectionHeader(title: 'Active Transfers'),
        const SizedBox(height: ZapTokens.space8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
          child: Column(
            children: List.generate(
              2,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: ZapTokens.space8),
                child: ZapCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 12,
                        width: 140,
                        color: ZapTokens.elevatedFor(context),
                      ),
                      const SizedBox(height: ZapTokens.space8),
                      Container(
                        height: 8,
                        width: 220,
                        color: ZapTokens.elevatedFor(context)
                            .withValues(alpha: 0.72),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
