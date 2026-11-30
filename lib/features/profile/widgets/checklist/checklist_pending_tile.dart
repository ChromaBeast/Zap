import 'package:material_ui/material_ui.dart';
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
      color: AppTokens.elevatedSurfaceFor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.r16),
        side: BorderSide(color: AppTokens.subtleBorderFor(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _handleTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space16,
            vertical: AppTokens.space12 + 2,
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
      return SizedBox(
        width: 36,
        height: 36,
        child: AppProgressIndicator(
          size: 36,
          strokeWidth: 2,
          color: AppTokens.accentFor(context),
        ),
      );
    }
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTokens.elevatedFor(context),
      ),
      child:
          Icon(widget.item.icon, size: 18, color: AppTokens.textFor(context)),
    );
  }
}
