import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';

enum ZapFileCardState { idle, hover, dragging, dropped, removed }

class ZapFileCard extends StatefulWidget {
  final String name;
  final String size;
  final String? date;
  final String? type;
  final ZapFileCardState state;
  final Widget? thumbnail;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const ZapFileCard({
    super.key,
    required this.name,
    required this.size,
    this.date,
    this.type,
    this.state = ZapFileCardState.idle,
    this.thumbnail,
    this.onTap,
    this.onRemove,
  });

  @override
  State<ZapFileCard> createState() => _ZapFileCardState();
}

class _ZapFileCardState extends State<ZapFileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textPrimary = ZapTokens.textFor(context);
    final textSecondary = ZapTokens.mutedTextFor(context);
    final visualState = _hovered && widget.state == ZapFileCardState.idle
        ? ZapFileCardState.hover
        : widget.state;
    final dragging = visualState == ZapFileCardState.dragging;
    final removed = visualState == ZapFileCardState.removed;
    final lifted = visualState == ZapFileCardState.hover ||
        dragging ||
        visualState == ZapFileCardState.dropped;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        key: ValueKey(visualState),
        tween: Tween(begin: 0, end: removed ? 1 : 0),
        duration: ZapMotion.transferDuration,
        curve: ZapMotion.ease,
        builder: (context, removeProgress, child) {
          return AnimatedSlide(
            offset: Offset(removed ? 1.25 : 0, lifted ? -0.035 : 0),
            duration: ZapMotion.hoverDuration,
            curve: ZapMotion.ease,
            child: AnimatedScale(
              scale: dragging
                  ? 1.035
                  : visualState == ZapFileCardState.dropped
                      ? 1.015
                      : 1,
              duration: ZapMotion.hoverDuration,
              curve: ZapMotion.spring,
              child: Transform.rotate(
                angle: dragging ? -math.pi / 90 : 0,
                child: Opacity(
                  opacity: removed ? 1 - removeProgress : 1,
                  child: child,
                ),
              ),
            ),
          );
        },
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(ZapTokens.r16),
            child: AnimatedContainer(
              duration: ZapMotion.hoverDuration,
              curve: ZapMotion.ease,
              padding: const EdgeInsets.all(ZapTokens.space12),
              decoration: BoxDecoration(
                color: ZapTokens.elevatedFor(context),
                borderRadius: BorderRadius.circular(ZapTokens.r16),
                border: Border.all(color: ZapTokens.borderFor(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: lifted ? 0.18 : 0.08),
                    blurRadius: lifted ? 26 : 12,
                    offset: Offset(0, lifted ? 12 : 5),
                  ),
                  if (visualState == ZapFileCardState.dropped)
                    BoxShadow(
                      color: ZapTokens.signalGreen.withValues(alpha: 0.24),
                      blurRadius: 24,
                    ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: ZapTokens.cardFor(context),
                      borderRadius: BorderRadius.circular(ZapTokens.r12),
                      border: Border.all(
                        color:
                            ZapTokens.borderFor(context).withValues(alpha: 0.6),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(ZapTokens.r12),
                      child: widget.thumbnail ??
                          const Icon(
                            LucideIcons.file,
                            color: ZapTokens.signalPurple,
                            size: 22,
                          ),
                    ),
                  ),
                  const SizedBox(width: ZapTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ZapTokens.titleMd.copyWith(
                            fontSize: 14,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: ZapTokens.space4),
                        Wrap(
                          spacing: ZapTokens.space8,
                          runSpacing: ZapTokens.space4,
                          children: [
                            _FileMeta(label: widget.size, color: textSecondary),
                            if ((widget.date ?? '').isNotEmpty)
                              _FileMeta(
                                  label: widget.date!, color: textSecondary),
                            if ((widget.type ?? '').isNotEmpty)
                              _FileMeta(
                                label: widget.type!,
                                color: ZapTokens.signalPurple,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (widget.onRemove != null) ...[
                    const SizedBox(width: ZapTokens.space8),
                    IconButton(
                      icon: const Icon(LucideIcons.x, size: 18),
                      onPressed: widget.onRemove,
                      tooltip: 'Remove file',
                      constraints: const BoxConstraints(
                        minWidth: 44,
                        minHeight: 44,
                      ),
                      color: textSecondary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FileMeta extends StatelessWidget {
  const _FileMeta({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: ZapTokens.label.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
