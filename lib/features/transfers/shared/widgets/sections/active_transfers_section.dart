import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_motion.dart';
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
import 'package:zap/shared/state/app_runtime.dart';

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

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
            const ZapSectionHeader(title: 'In Progress'),
            const SizedBox(height: ZapTokens.space8),
          ],
          if (activeOnly.isNotEmpty) ...[
            _ConveyorBelt(
              transferCount: activeOnly.length,
              attentionCount: attentionNeeded.length,
            ),
            const SizedBox(height: ZapTokens.space12),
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

class _ConveyorBelt extends StatefulWidget {
  const _ConveyorBelt({
    required this.transferCount,
    required this.attentionCount,
  });

  final int transferCount;
  final int attentionCount;

  @override
  State<_ConveyorBelt> createState() => _ConveyorBeltState();
}

class _ConveyorBeltState extends State<_ConveyorBelt>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ZapMotion.transferDuration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16),
      child: Semantics(
        label:
            '${widget.transferCount} active transfer(s) moving through the transfer conveyor',
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: ZapTokens.signalBlue.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            border: Border.all(
              color: ZapTokens.signalBlue.withValues(alpha: 0.14),
            ),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return CustomPaint(
                painter: _ConveyorPainter(
                  progress: _controller.value,
                  transferCount: widget.transferCount,
                  attentionCount: widget.attentionCount,
                  color: ZapTokens.signalBlue,
                  warningColor: ZapTokens.signalAmber,
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: ZapTokens.space12),
                    child: Text(
                      '${widget.transferCount} moving',
                      style: ZapTokens.label.copyWith(
                        color: ZapTokens.textFor(context),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ConveyorPainter extends CustomPainter {
  const _ConveyorPainter({
    required this.progress,
    required this.transferCount,
    required this.attentionCount,
    required this.color,
    required this.warningColor,
  });

  final double progress;
  final int transferCount;
  final int attentionCount;
  final Color color;
  final Color warningColor;

  @override
  void paint(Canvas canvas, Size size) {
    final beltPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: 0.36);
    final y = size.height / 2;
    canvas.drawLine(
      Offset(18, y),
      Offset(size.width - 18, y),
      beltPaint,
    );

    final segmentPaint = Paint()..style = PaintingStyle.fill;
    final segmentCount = math.max(4, transferCount + 3);
    for (var i = 0; i < segmentCount; i++) {
      final phase = (progress + i / segmentCount) % 1;
      final x = 22 + phase * (size.width - 80);
      final lift = math.sin(phase * math.pi) * 7;
      final isAttention = attentionCount > 0 && i == 0;
      segmentPaint.color = (isAttention ? warningColor : color).withValues(
        alpha: 0.18 + (1 - phase) * 0.36,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(x, y - lift),
            width: 18,
            height: 12,
          ),
          const Radius.circular(4),
        ),
        segmentPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ConveyorPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.transferCount != transferCount ||
      oldDelegate.attentionCount != attentionCount ||
      oldDelegate.color != color ||
      oldDelegate.warningColor != warningColor;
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
