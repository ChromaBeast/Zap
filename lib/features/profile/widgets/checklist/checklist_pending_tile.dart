import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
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
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _handleTap,
        borderRadius: BorderRadius.circular(AppTokens.r12),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12,
            vertical: AppTokens.space12,
          ),
          child: Row(
            children: [
              _buildIndicator(context),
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
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.mutedTextFor(context),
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

  Widget _buildIndicator(BuildContext context) {
    if (_busy) {
      return const SizedBox(
        width: 24,
        height: 24,
        child: AppProgressIndicator(
          size: 24,
          strokeWidth: 2,
          color: AppTokens.signalBlue,
        ),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTokens.mutedTextFor(context).withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
    );
  }
}
