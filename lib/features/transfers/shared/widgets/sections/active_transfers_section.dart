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
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/state/zap.dart';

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

      // Sort: items needing action first, then active, then terminal.
      final sorted = [...combined]
        ..sort((a, b) {
          final aNeeds = (a.actionLabel != null) ? 0 : 1;
          final bNeeds = (b.actionLabel != null) ? 0 : 1;
          return aNeeds.compareTo(bNeeds);
        });

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PromotedNotificationsBanner(),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
            child: Text(
              'Transfers',
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _TransferGroupList(transfers: sorted),
          const SizedBox(height: AppTokens.space16),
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
          child: TransferProgressItem(
            key: ValueKey('item_${transfer.id}'),
            transfer: transfer,
          ),
        );
      },
    );
  }
}
