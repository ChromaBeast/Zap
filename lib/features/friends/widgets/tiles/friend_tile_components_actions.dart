part of 'friend_tile_components.dart';

class FriendIconButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback? onPressed;

  const FriendIconButton({
    super.key,
    required this.isFavorite,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isFavorite ? const Color(0xFFF4B73B) : AppTheme.primaryColor;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isFavorite ? 0.16 : 0.07),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isFavorite
                  ? color.withValues(alpha: 0.12)
                  : theme.dividerColor.withValues(alpha: 0.7),
            ),
          ),
          child: Icon(
            isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
            color: isFavorite ? const Color(0xFFF1A91B) : color,
            size: 20,
          ),
        ),
      ),
    );
  }
}
