import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_avatar.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_list_tile.dart';

/// Friend row with avatar, online dot, and optional send action.
///
/// Props: `name`, `subtitle`, `isOnline`, `onTap`, `onSend`, and `trailing`.
///
/// Example:
/// ```dart
/// AppFriendTile(name: 'Ava', isOnline: true, onSend: send)
/// ```
class AppFriendTile extends StatelessWidget {
  final String name;
  final String? subtitle;
  final bool isOnline;
  final VoidCallback? onTap;
  final VoidCallback? onSend;
  final Widget? trailing;

  const AppFriendTile({
    super.key,
    required this.name,
    this.subtitle,
    this.isOnline = false,
    this.onTap,
    this.onSend,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return AppListTile(
      leading: AppAvatar(
        initials: name.isEmpty ? '?' : name.substring(0, 1),
        size: 40,
        statusColor: isOnline ? AppTokens.signalGreen : null,
      ),
      title: name,
      subtitle: subtitle,
      trailing: trailing ??
          (onSend == null
              ? null
              : AppButton(
                  label: AppCopy.text('uif28e14cf'),
                  variant: AppButtonVariant.secondary,
                  compact: true,
                  onTap: onSend,
                )),
      onTap: onTap,
    );
  }
}
