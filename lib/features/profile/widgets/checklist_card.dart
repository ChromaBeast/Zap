import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/setup_item.dart';

class ChecklistCard extends StatefulWidget {
  final SetupItem item;
  final bool active;

  const ChecklistCard({
    super.key,
    required this.item,
    required this.active,
  });

  @override
  State<ChecklistCard> createState() => _ChecklistCardState();
}

class _ChecklistCardState extends State<ChecklistCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _glowAnimation;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(covariant ChecklistCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final shouldPulse = widget.active &&
        !widget.item.complete &&
        !AppMotion.isReduced(context);
    if (shouldPulse && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!shouldPulse && _pulseController.isAnimating) {
      _pulseController.stop();
    }
  }

  Future<void> _handleAction() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.item.action();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    final cardBg = widget.item.complete
        ? (isDark ? AppTokens.surfaceDark : AppTokens.surface).withValues(alpha: 0.5)
        : (isDark ? AppTokens.raisedDark : AppTokens.raised);

    final iconBg = widget.item.complete
        ? AppTokens.signalGreen.withValues(alpha: 0.12)
        : widget.item.color.withValues(alpha: 0.12);

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        final reduced = AppMotion.isReduced(context);
        final activePulse =
            widget.active && !widget.item.complete && reduced
                ? 1.0
                : _glowAnimation.value;
        final borderGlow = widget.active && !widget.item.complete
            ? widget.item.color.withValues(alpha: 0.2 + 0.25 * activePulse)
            : AppTokens.borderFor(context).withValues(alpha: 0.05);

        return AppCard(
          color: cardBg,
          borderColor: borderGlow,
          borderRadius: AppTokens.r16,
          elevated: widget.active && !widget.item.complete,
          glow: widget.active && !widget.item.complete
              ? widget.item.color.withValues(alpha: 0.15 * activePulse)
              : null,
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                  boxShadow: [
                    if (widget.active && !widget.item.complete)
                      BoxShadow(
                        color: widget.item.color.withValues(alpha: 0.12 + 0.15 * activePulse),
                        blurRadius: 8 + 6 * activePulse,
                      ),
                  ],
                ),
                child: Icon(
                  widget.item.complete ? Icons.check_rounded : widget.item.icon,
                  color: widget.item.complete ? AppTokens.signalGreen : widget.item.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppTokens.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.item.title,
                      style: AppTokens.titleMd.copyWith(
                        color: AppTokens.textFor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space4),
                    Text(
                      widget.item.subtitle,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              if (widget.item.complete)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space12,
                    vertical: AppTokens.space4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.signalGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.r12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_rounded, color: AppTokens.signalGreen, size: 14),
                      const SizedBox(width: AppTokens.space4),
                      Text(
                        'Ready',
                        style: AppTokens.label.copyWith(
                          color: AppTokens.signalGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                AppButton(
                  label: widget.item.actionLabel ?? 'Configure',
                  size: AppButtonSize.sm,
                  foregroundColor: widget.item.color,
                  backgroundColor: widget.item.color.withValues(alpha: 0.1),
                  isLoading: _busy,
                  onTap: _handleAction,
                ),
            ],
          ),
        );
      },
    );
  }
}
