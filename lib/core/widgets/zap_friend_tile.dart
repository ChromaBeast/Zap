import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';

/// Friend row with avatar, online dot, and optional send action.
///
/// Props: `name`, `subtitle`, `isOnline`, `onTap`, `onSend`, and `trailing`.
///
/// Example:
/// ```dart
/// ZapFriendTile(name: 'Ava', isOnline: true, onSend: send)
/// ```
class ZapFriendTile extends StatelessWidget {
  final String name;
  final String? subtitle;
  final bool isOnline;
  final VoidCallback? onTap;
  final VoidCallback? onSend;
  final Widget? trailing;

  const ZapFriendTile({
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
    return ZapListTile(
      leading: ZapAvatar(
        initials: name.isEmpty ? '?' : name.substring(0, 1),
        size: 40,
        statusColor: isOnline ? ZapTokens.signalGreen : null,
      ),
      title: name,
      subtitle: subtitle,
      trailing: trailing ??
          (onSend == null
              ? null
              : ZapButton(
                  label: 'Send',
                  variant: ZapButtonVariant.secondary,
                  compact: true,
                  onTap: onSend,
                )),
      onTap: onTap,
    );
  }
}
