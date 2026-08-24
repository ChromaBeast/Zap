import 'package:flutter/material.dart';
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

class _ChecklistCardState extends State<ChecklistCard> {
  bool _busy = false;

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
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final complete = widget.item.complete;

    final cardBg = complete
        ? (isDark ? AppTokens.surfaceDark : AppTokens.surface).withValues(alpha: 0.4)
        : (isDark ? AppTokens.raisedDark : AppTokens.raised);

    final iconBg = complete
        ? AppTokens.signalGreen.withValues(alpha: 0.12)
        : widget.item.color.withValues(alpha: 0.12);

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(
          color: complete
              ? AppTokens.borderFor(context).withValues(alpha: 0.06)
              : (widget.active
                  ? widget.item.color.withValues(alpha: 0.35)
                  : AppTokens.borderFor(context)),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              complete ? Icons.check_rounded : widget.item.icon,
              color: complete ? AppTokens.signalGreen : widget.item.color,
              size: 20,
            ),
          ),
          const SizedBox(width: AppTokens.space16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.item.subtitle,
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          if (complete)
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
                  const SizedBox(width: 4),
                  Text(
                    'Ready',
                    style: AppTokens.label.copyWith(
                      color: AppTokens.signalGreen,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            )
          else
            AppButton(
              label: widget.item.actionLabel ?? 'Allow',
              size: AppButtonSize.sm,
              foregroundColor: Colors.white,
              backgroundColor: widget.item.color,
              isLoading: _busy,
              onTap: _handleAction,
            ),
        ],
      ),
    );
  }
}
