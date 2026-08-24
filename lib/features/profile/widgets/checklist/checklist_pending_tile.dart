import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/models/setup_item.dart';

class ChecklistPendingTile extends StatefulWidget {
  final SetupItem item;
  final VoidCallback? onCompleted;

  const ChecklistPendingTile({
    super.key,
    required this.item,
    this.onCompleted,
  });

  @override
  State<ChecklistPendingTile> createState() => _ChecklistPendingTileState();
}

class _ChecklistPendingTileState extends State<ChecklistPendingTile> {
  bool _busy = false;

  Future<void> _handleTap() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.item.action();
      widget.onCompleted?.call();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final bg = isDark
        ? AppTokens.surfaceDark.withValues(alpha: 0.6)
        : AppTokens.surface.withValues(alpha: 0.8);
    final borderColor = AppTokens.borderFor(context).withValues(alpha: 0.12);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(AppTokens.r16),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              _buildIndicator(isDark),
              const SizedBox(width: AppTokens.space12),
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
                    if (widget.item.subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.item.subtitle,
                        style: AppTokens.bodyMd.copyWith(
                          color: AppTokens.mutedTextFor(context),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              _buildTrailing(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(bool isDark) {
    if (_busy) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.3)
              : Colors.black.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
    );
  }

  Widget _buildTrailing(BuildContext context) {
    if (widget.item.estimatedTime != null) {
      return Text(
        widget.item.estimatedTime!,
        style: AppTokens.bodyMd.copyWith(
          color: AppTokens.mutedTextFor(context),
          fontSize: 12,
        ),
      );
    }
    return Icon(
      Icons.arrow_forward_ios_rounded,
      size: 14,
      color: AppTokens.mutedTextFor(context),
    );
  }
}
