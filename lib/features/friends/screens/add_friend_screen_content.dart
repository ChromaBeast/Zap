part of 'add_friend_screen.dart';

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({
    required this.result,
    required this.onSendRequest,
    required this.onInvite,
    required this.onBlock,
    required this.isProcessing,
  });

  final FriendSearchResult result;
  final VoidCallback onSendRequest;
  final VoidCallback onInvite;
  final VoidCallback? onBlock;
  final bool isProcessing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = _statusText(result);
    final subtitleColor = theme.colorScheme.onSurface.withValues(alpha: 0.62);
    final initial =
        result.primaryLabel.isNotEmpty ? result.primaryLabel[0].toUpperCase() : 'U';

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.kind == FriendSearchKind.invite ? 'Invite' : 'Search Result',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.primaryLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (result.displayName.trim().isNotEmpty &&
                        result.displayName.trim().toLowerCase() !=
                            result.email.trim().toLowerCase()) ...[
                      const SizedBox(height: 4),
                      Text(
                        result.email,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: subtitleColor,
                        ),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Text(
                      status,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: subtitleColor,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (result.kind == FriendSearchKind.invite)
            FilledButton.icon(
              onPressed: isProcessing ? null : onInvite,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: const Text('Share Invite'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: AppTheme.primaryColor,
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed:
                        isProcessing || !result.canSendRequest ? null : onSendRequest,
                    icon: const Icon(Icons.person_add_alt_1_rounded),
                    label: const Text('Send Request'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      backgroundColor: AppTheme.primaryColor,
                    ),
                  ),
                ),
                if (onBlock != null) ...[
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: isProcessing ? null : onBlock,
                    icon: const Icon(Icons.block_rounded),
                    label: const Text('Block'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      foregroundColor: AppTheme.errorColor,
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }

  String _statusText(FriendSearchResult result) {
    if (result.kind == FriendSearchKind.invite) {
      return 'No UniShare account was found for this email yet. You can send an invite instead.';
    }

    switch (result.relationship) {
      case FriendRelationshipState.self:
        return 'This is your account.';
      case FriendRelationshipState.friend:
        return 'You are already connected.';
      case FriendRelationshipState.outgoingRequest:
        return 'You already sent a friend request.';
      case FriendRelationshipState.incomingRequest:
        return 'This person already sent you a request. Check the Requests tab.';
      case FriendRelationshipState.eligible:
        if (!result.acceptsInvites) {
          return 'This person is not accepting new requests right now.';
        }
        return 'Ready to add. They are discoverable by exact email.';
    }
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}
