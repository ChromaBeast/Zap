part of 'privacy_discovery_sheet.dart';

class _VisibilityTile extends StatelessWidget {
  const _VisibilityTile({
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  final FriendDiscoveryVisibility value;
  final FriendDiscoveryVisibility groupValue;
  final ValueChanged<FriendDiscoveryVisibility>? onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final accent = AppTokens.accentFor(context);
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(value),
      borderRadius: BorderRadius.circular(AppTokens.r16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.08)
              : AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r16),
          border: Border.all(
            color: selected ? accent : AppTokens.subtleBorderFor(context),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 22,
                color: selected ? accent : AppTokens.tertiaryTextFor(context),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value.label,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value.description,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedUserTile extends StatelessWidget {
  const _BlockedUserTile({
    required this.user,
    required this.onUnblock,
  });

  final BlockedUser user;
  final VoidCallback? onUnblock;

  @override
  Widget build(BuildContext context) {
    final initial =
        user.primaryLabel.isNotEmpty ? user.primaryLabel[0].toUpperCase() : 'U';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppTokens.elevatedFor(context),
            child: Text(
              initial,
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.primaryLabel,
                  style: AppTokens.titleMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
                ),
                if (user.email.trim().isNotEmpty)
                  Text(
                    user.email,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
              ],
            ),
          ),
          AppButton(
            onTap: onUnblock,
            label: AppCopy.text('ui987c7d5f'),
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
          ),
        ],
      ),
    );
  }
}
