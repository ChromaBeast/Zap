import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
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
          return _FileCardMotion(
            child: child,
            visualState: visualState,
            dragging: dragging,
            lifted: lifted,
            removed: removed,
            removeProgress: removeProgress,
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
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space8,
                vertical: AppTokens.space8,
              ),
              decoration: BoxDecoration(
                color: lifted
                    ? AppTokens.cardFor(context)
                    : AppTokens.cardFor(context).withValues(alpha: 0),
                borderRadius: BorderRadius.circular(AppTokens.r16),
                border: Border.all(
                  color: visualState == AppFileCardState.dropped
                      ? AppTokens.successFor(context)
                      : dragging
                          ? AppTokens.subtleBorderFor(context)
                          : AppTokens.subtleBorderFor(context)
                              .withValues(alpha: 0),
                ),
              ),
              child: _FileCardRow(
                textPrimary: textPrimary,
                textSecondary: textSecondary,
                thumbnail: widget.thumbnail,
                name: widget.name,
                type: widget.type,
                size: widget.size,
                date: widget.date,
                onRemove: widget.onRemove,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.parts, required this.color});

  final List<String> parts;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) children.add(_FileMeta(label: ' · ', color: color));
      children.add(Flexible(child: _FileMeta(label: parts[i], color: color)));
    }
    return Row(children: children);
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
      style: AppTokens.bodyMd.copyWith(fontSize: 13, color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _FileCardRow extends StatelessWidget {
  const _FileCardRow({
    required this.textPrimary,
    required this.textSecondary,
    required this.thumbnail,
    required this.name,
    required this.type,
    required this.size,
    required this.date,
    required this.onRemove,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Widget? thumbnail;
  final String name;
  final String? type;
  final String size;
  final String? date;
  final void Function()? onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 44,
          height: 44,
          child: thumbnail ??
              DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTokens.signalPurple.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppTokens.r12),
                ),
                child: Icon(
                  LucideIcons.file,
                  color: AppTokens.isDark(context)
                      ? AppTokens.signalPurple
                      : AppTokens.friendStrong,
                  size: 22,
                ),
              ),
        ),
        const SizedBox(width: AppTokens.space16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.titleMd.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: AppTokens.space2),
              _MetaLine(
                parts: [
                  if ((type ?? '').isNotEmpty) type!,
                  size,
                  if ((date ?? '').isNotEmpty) date!,
                ],
                color: textSecondary,
              ),
            ],
          ),
        ),
        if (onRemove != null) ...[
          const SizedBox(width: AppTokens.space8),
          IconButton(
            icon: const Icon(LucideIcons.x, size: 20),
            onPressed: onRemove,
            tooltip: AppCopy.text('uiabcd3a39'),
            constraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 44,
            ),
            color: textPrimary,
          ),
        ],
      ],
    );
  }
}

class _FileCardMotion extends StatelessWidget {
  const _FileCardMotion({
    required this.child,
    required this.visualState,
    required this.dragging,
    required this.lifted,
    required this.removed,
    required this.removeProgress,
  });

  final Widget? child;
  final AppFileCardState visualState;
  final bool dragging;
  final bool lifted;
  final bool removed;
  final double removeProgress;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    return AnimatedSlide(
      offset: Offset(removed ? 1.25 : 0, lifted ? -0.015 : 0),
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
  }
}
