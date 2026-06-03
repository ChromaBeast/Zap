import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';

class FriendsTab extends StatelessWidget {
  final FriendsFeatureState controller;

  const FriendsTab({super.key, required this.controller});

  String _friendLabel(Friend friend) {
    if (friend.friendDisplayName.trim().isNotEmpty) {
      return friend.friendDisplayName.trim();
    }
    final email = friend.friendEmail.trim();
    return email.contains('@') ? email.split('@').first : email;
  }

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final list = controller.friends;
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (list.isEmpty) {
        return const ZapEmptyState(
          title: 'No Friends Yet',
          subtitle: 'Add a friend to start sharing files directly.',
        );
      }

      final q = controller.listQuery.value.trim().toLowerCase();
      final filtered = list.where((friend) {
        if (q.isEmpty) return true;
        final label = _friendLabel(friend);
        return label.toLowerCase().contains(q) || friend.friendEmail.toLowerCase().contains(q);
      }).toList();

      final online = filtered.where((f) => f.isOnline.value).toList();
      final offline = filtered.where((f) => !f.isOnline.value).toList();

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20, vertical: ZapTokens.space12),
            child: ZapSearchBar(
              hint: 'Search friends...',
              onChanged: (value) => controller.listQuery.value = value,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
              children: [
                if (online.isNotEmpty) ...[
                  if (online.length > 3)
                    const ZapSectionHeader(title: 'Online', dim: true),
                  ...online.map((f) => _buildFriendTile(context, f, isOnline: true)),
                  const SizedBox(height: ZapTokens.space16),
                ],
                if (offline.isNotEmpty) ...[
                  const ZapSectionHeader(title: 'Offline', dim: true),
                  const SizedBox(height: ZapTokens.space8),
                  ...offline.map((f) => _buildFriendTile(context, f, isOnline: false)),
                  const SizedBox(height: ZapTokens.space16),
                ],
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildFriendTile(BuildContext context, Friend f, {required bool isOnline}) {
    final name = _friendLabel(f);
    final remoteShare = Zap.find<RemoteShareWorkflow>();

    return Padding(
      padding: const EdgeInsets.only(bottom: ZapTokens.space8),
      child: ZapCard(
        child: Row(
          children: [
            _PulsePresenceRing(
              active: isOnline,
              child: ZapAvatar(
                initials: name.substring(0, 1),
                size: 40,
                statusColor: isOnline ? ZapTokens.signalGreen : null,
              ),
            ),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    f.friendEmail,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.tertiaryTextFor(context),
                    ),
                  ),
                ],
              ),
            ),
            ZapIconButton(
              icon: LucideIcons.send,
              glow: isOnline,
              onTap: () async {
                final picked = await remoteShare.pickFilesForSend(replaceSelection: true);
                if (picked) {
                  await remoteShare.sendFilesToFriendAndRemember(f);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PulsePresenceRing extends StatefulWidget {
  final Widget child;
  final bool active;

  const _PulsePresenceRing({required this.child, required this.active});

  @override
  State<_PulsePresenceRing> createState() => _PulsePresenceRingState();
}

class _PulsePresenceRingState extends State<_PulsePresenceRing> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    if (widget.active) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _PulsePresenceRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) return widget.child;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.12);
        final opacity = 1.0 - _controller.value;
        return Stack(
          alignment: Alignment.center,
          children: [
            Transform.scale(
              scale: scale,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: ZapTokens.signalGreen.withValues(alpha: opacity * 0.6),
                    width: 2.0,
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}
