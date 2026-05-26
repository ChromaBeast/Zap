import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/widgets/surfaces/section_header.dart';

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
      if (!mounted) return;
      setState(() {
        _isActivated = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return _LoadingSection();
    }
    if (!_isActivated) {
      return const SizedBox.shrink();
    }

    final remoteController = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'ActiveTransfersSection.build.remoteController',
    );
    final friendController = Zap.maybeFind<FriendShareWorkflow>(
      from: 'ActiveTransfersSection.build.friendController',
    );
    final offlineNearby = Zap.maybeFind<OfflineNearbyService>(
      from: 'ActiveTransfersSection.build.offlineNearby',
    );
    final lanDirect = Zap.maybeFind<LanDirectTransportService>(
      from: 'ActiveTransfersSection.build.lanDirect',
    );
    final nearbyNative = Zap.maybeFind<NearbyNativeTransportService>(
      from: 'ActiveTransfersSection.build.nearbyNative',
    );

    if (remoteController == null ||
        friendController == null ||
        offlineNearby == null ||
        lanDirect == null ||
        nearbyNative == null) {
      return _LoadingSection();
    }

    return AppSignalBuilder(() {
      final combined = <ActiveTransfer>[
        ...remoteController.activeRemoteTransfers,
        ...friendController.transfers,
        ...lanDirect.activeTransfers,
        ...nearbyNative.activeTransfers,
        ...offlineNearby.activeTransfers,
      ];

      if (combined.isEmpty) {
        return const SizedBox.shrink();
      }

      final attentionNeeded = combined
          .where((item) =>
              item.actionLabel != null || item.secondaryActionLabel != null)
          .toList(growable: false);
      final activeOnly = combined
          .where((item) =>
              item.actionLabel == null && item.secondaryActionLabel == null)
          .toList(growable: false);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: attentionNeeded.isNotEmpty
                ? 'Needs Attention'
                : 'Active Transfers',
            icon: Icons.swap_horiz,
          ),
          const SizedBox(height: 16),
          if (attentionNeeded.isNotEmpty) ...[
            Text(
              'Incoming requests, retries, and other decisions stay here until you act on them.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.68),
                    height: 1.35,
                  ),
            ),
            const SizedBox(height: 12),
          ],
          if (attentionNeeded.isNotEmpty)
            _TransferGroupList(transfers: attentionNeeded),
          if (attentionNeeded.isNotEmpty && activeOnly.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'In Progress',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
            const SizedBox(height: 10),
          ],
          if (activeOnly.isNotEmpty) _TransferGroupList(transfers: activeOnly),
          const SizedBox(height: 16),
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
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return TransferProgressItem(transfer: transfers[index]);
      },
    );
  }
}

class _LoadingSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dividerColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Active Transfers',
          icon: Icons.swap_horiz,
        ),
        const SizedBox(height: 16),
        for (var index = 0; index < 3; index++) ...[
          _LoadingTransferCard(
            dividerColor: dividerColor,
            theme: theme,
          ),
          if (index < 2) const SizedBox(height: 12),
        ],
        const SizedBox(height: 16),
      ],
    );
  }
}

class _LoadingTransferCard extends StatelessWidget {
  const _LoadingTransferCard({
    required this.dividerColor,
    required this.theme,
  });

  final Color dividerColor;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 12,
            width: MediaQuery.sizeOf(context).width * 0.42,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 10,
            width: MediaQuery.sizeOf(context).width * 0.3,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            height: 10,
            width: double.infinity,
            decoration: BoxDecoration(
              color: dividerColor,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}
