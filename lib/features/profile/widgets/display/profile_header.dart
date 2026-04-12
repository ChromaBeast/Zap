import 'package:flutter/material.dart';
import 'package:zap/shared/widgets/identity/deterministic_avatar.dart';

class ProfileHeader extends StatelessWidget {
  final String? uid;
  final String name;
  final String email;
  final VoidCallback onEdit;
  final VoidCallback onShowQr;

  const ProfileHeader({
    super.key,
    required this.uid,
    required this.name,
    required this.email,
    required this.onEdit,
    required this.onShowQr,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.cardColor.withValues(alpha: 0.98),
            theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.78),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.82),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _Avatar(
                uid: uid,
                name: name,
                email: email,
                onEdit: onEdit,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      email,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.58),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ActionChip(
            avatar: const Icon(Icons.qr_code_rounded, size: 18),
            label: const Text('Show My QR'),
            onPressed: onShowQr,
            side: BorderSide(color: theme.dividerColor),
            backgroundColor: theme.cardColor,
            labelStyle: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          ),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.uid,
    required this.name,
    required this.email,
    required this.onEdit,
  });

  final String? uid;
  final String name;
  final String email;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Stack(
      children: [
        DeterministicAvatar(
          uid: uid,
          email: email,
          displayName: name,
          radius: 44,
          iconSize: 34,
        ),
        Positioned(
          bottom: 2,
          right: 2,
          child: Material(
            color: Colors.transparent,
            child: InkResponse(
              onTap: onEdit,
              radius: 24,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 3,
                  ),
                ),
                child: const Icon(
                  Icons.edit_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
