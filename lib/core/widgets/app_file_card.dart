import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum AppFileCardState { idle, hover, dragging, dropped, removed }

class AppFileCard extends StatefulWidget {
  final String name;
  final String size;
  final String? date;
  final String? type;
  final AppFileCardState state;
  final Widget? thumbnail;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  const AppFileCard({
    super.key,
    required this.name,
    required this.size,
    this.date,
    this.type,
    this.state = AppFileCardState.idle,
    this.thumbnail,
    this.onTap,
    this.onRemove,
  });

  @override
  State<AppFileCard> createState() => _ZapFileCardState();
}

class _ZapFileCardState extends State<AppFileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textPrimary = AppTokens.textFor(context);
    final textSecondary = AppTokens.mutedTextFor(context);
    final visualState = _hovered && widget.state == AppFileCardState.idle
        ? AppFileCardState.hover
        : widget.state;
    final dragging = visualState == AppFileCardState.dragging;
    final removed = visualState == AppFileCardState.removed;
    final lifted = visualState == AppFileCardState.hover ||
        dragging ||
        visualState == AppFileCardState.dropped;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TweenAnimationBuilder<double>(
        key: ValueKey(visualState),
        tween: Tween(begin: 0, end: removed ? 1 : 0),
        duration: AppMotion.transferDuration,
        curve: AppMotion.ease,
        builder: (context, removeProgress, child) {
          return AnimatedSlide(
            offset: Offset(removed ? 1.25 : 0, lifted ? -0.035 : 0),
            duration: AppMotion.hoverDuration,
            curve: AppMotion.ease,
            child: AnimatedScale(
              scale: dragging
                  ? 1.035
                  : visualState == AppFileCardState.dropped
                      ? 1.015
                      : 1,
              duration: AppMotion.hoverDuration,
              curve: AppMotion.spring,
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
            borderRadius: BorderRadius.circular(AppTokens.r16),
            child: AnimatedContainer(
              duration: AppMotion.hoverDuration,
              curve: AppMotion.ease,
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(
                color: AppTokens.elevatedFor(context),
                borderRadius: BorderRadius.circular(AppTokens.r16),
                border: Border.all(color: AppTokens.borderFor(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: lifted ? 0.18 : 0.08),
                    blurRadius: lifted ? 26 : 12,
                    offset: Offset(0, lifted ? 12 : 5),
                  ),
                  if (visualState == AppFileCardState.dropped)
                    BoxShadow(
                      color: AppTokens.signalGreen.withValues(alpha: 0.24),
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
                      color: AppTokens.cardFor(context),
                      borderRadius: BorderRadius.circular(AppTokens.r12),
                      border: Border.all(
                        color:
                            AppTokens.borderFor(context).withValues(alpha: 0.6),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.r12),
                      child: widget.thumbnail ??
                          const Icon(
                            LucideIcons.file,
                            color: AppTokens.signalPurple,
                            size: 22,
                          ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTokens.titleMd.copyWith(
                            fontSize: 14,
                            color: textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Wrap(
                          spacing: AppTokens.space8,
                          runSpacing: AppTokens.space4,
                          children: [
                            _FileMeta(label: widget.size, color: textSecondary),
                            if ((widget.date ?? '').isNotEmpty)
                              _FileMeta(
                                  label: widget.date!, color: textSecondary),
                            if ((widget.type ?? '').isNotEmpty)
                              _FileMeta(
                                label: widget.type!,
                                color: AppTokens.signalPurple,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (widget.onRemove != null) ...[
                    const SizedBox(width: AppTokens.space8),
                    IconButton(
                      icon: const Icon(LucideIcons.x, size: 18),
                      onPressed: widget.onRemove,
                      tooltip: AppCopy.text('uiabcd3a39'),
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
      style: AppTokens.label.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
