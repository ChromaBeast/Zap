import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/widgets/transfer/transfer_progress_item.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/widgets/promoted_notifications_banner.dart';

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
          _LoadingSection(),
          SizedBox(height: AppTokens.space24),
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
          _LoadingSection(),
          SizedBox(height: AppTokens.space24),
        ],
      );
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
          const PromotedNotificationsBanner(),
          AppGlassCard(
            blur: 20,
            opacity: isDark ? 0.45 : 0.65,
            padding: const EdgeInsets.all(AppTokens.space16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space8),
                  child: Text(
                    attentionNeeded.isNotEmpty ? 'Needs Attention' : 'Active Transfers',
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                if (attentionNeeded.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
                    child: Text(
                      'Incoming requests, retries, and other decisions require action.',
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                  ),
                  _TransferGroupList(transfers: attentionNeeded),
                ],
                if (attentionNeeded.isNotEmpty && activeOnly.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space16),
                  const _HairlineDivider(),
                  const SizedBox(height: AppTokens.space12),
                ],
                if (activeOnly.isNotEmpty) ...[
                  _TransferGroupList(transfers: activeOnly),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space24),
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
      separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
      itemBuilder: (context, index) => TransferProgressItem(transfer: transfers[index]),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
            child: Text(
              'Active Transfers',
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Column(
            children: List.generate(
              2,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space8),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppTokens.elevatedFor(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              height: 12,
                              width: 120,
                              color: AppTokens.elevatedFor(context),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              height: 8,
                              width: 180,
                              color: AppTokens.elevatedFor(context).withValues(alpha: 0.72),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
      color: AppTokens.inkTertiary.withValues(alpha: 0.15),
    );
  }
}
