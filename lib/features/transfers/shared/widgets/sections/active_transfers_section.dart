import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/theme/app_spacing.dart';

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

    if (remote == null || friend == null || offline == null || lan == null || native == null) {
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
          .where((item) => item.actionLabel != null || item.secondaryActionLabel != null)
          .toList();
      final activeOnly = combined
          .where((item) => item.actionLabel == null && item.secondaryActionLabel == null)
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZapSectionHeader(
            title: attentionNeeded.isNotEmpty ? 'Needs Attention' : 'Active Transfers',
          ),
          const SizedBox(height: AppSpacing.sm),
          if (attentionNeeded.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                'Incoming requests, retries, and other decisions require action.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey[400]
                          : Colors.grey[600],
                    ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _TransferGroupList(transfers: attentionNeeded),
          ],
          if (attentionNeeded.isNotEmpty && activeOnly.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            const ZapSectionHeader(title: 'In Progress'),
            const SizedBox(height: AppSpacing.sm),
          ],
          if (activeOnly.isNotEmpty) _TransferGroupList(transfers: activeOnly),
          const SizedBox(height: AppSpacing.md),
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
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) => TransferProgressItem(transfer: transfers[index]),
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
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Column(
            children: List.generate(
              2,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ZapCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 12, width: 140, color: Colors.grey[300]),
                      const SizedBox(height: 8),
                      Container(height: 8, width: 220, color: Colors.grey[200]),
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
