import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/models/setup_item.dart';

/// A step still to do: tapping the row runs its one action.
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
    return AppSettingsTile(
      icon: widget.item.icon,
      title: widget.item.title,
      subtitle: widget.item.subtitle.isEmpty ? null : widget.item.subtitle,
      trailing: _busy
          ? AppProgressIndicator(
              size: 20,
              strokeWidth: 2,
              color: AppTokens.accentFor(context),
            )
          : const AppSettingsChevron(),
      onTap: _handleTap,
    );
  }
}
