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
    final bg = isDark ? AppTokens.raisedDark : Colors.white;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : const Color(0xFFE5E7EB);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(AppTokens.r18),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16 + 2,
            vertical: AppTokens.space16,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppTokens.r18),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            children: [
              _buildIndicator(isDark),
              const SizedBox(width: AppTokens.space12 + 2),
              Expanded(
                child: Text(
                  widget.item.title,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
              if (widget.item.estimatedTime != null)
                Text(
                  widget.item.estimatedTime!,
                  style: TextStyle(
                    color: isDark
                        ? AppTokens.inkSecDk
                        : const Color(0xFF8A8D93),
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIndicator(bool isDark) {
    if (_busy) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.28)
              : const Color(0xFFD1D5DB),
          width: 1.5,
        ),
      ),
    );
  }
}
