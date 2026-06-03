import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_search_bar.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/shared/state/app_runtime.dart';

class FriendsTab extends StatelessWidget {
  final FriendsFeatureState controller;

  const FriendsTab({
    super.key,
    required this.controller,
  });

  String _friendLabel(Friend friend) {
    if (friend.friendDisplayName.trim().isNotEmpty) {
      return friend.friendDisplayName.trim();
    }
    final email = friend.friendEmail.trim();
    if (email.contains('@')) {
      return email.split('@').first;
    }
    return email.isNotEmpty ? email : 'Friend';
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
          iconData: LucideIcons.users,
          headline: 'No Friends Yet',
          subtext: 'Add a friend to start sharing files directly.',
        );
      }

      final q = controller.listQuery.value.trim().toLowerCase();
      final filtered = list.where((friend) {
        if (q.isEmpty) return true;
        final label = _friendLabel(friend);
        return label.toLowerCase().contains(q) ||
            friend.friendEmail.toLowerCase().contains(q);
      }).toList();

      final grouped = <String, List<Friend>>{};
      for (final friend in filtered) {
        final name = _friendLabel(friend);
        final firstLetter = name.isNotEmpty ? name[0].toUpperCase() : '#';
        grouped.putIfAbsent(firstLetter, () => []).add(friend);
      }
      final sortedLetters = grouped.keys.toList()..sort();

      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(ZapTokens.space16),
            child: ZapSearchBar(
              hint: 'Search friends...',
              onChanged: (value) => controller.listQuery.value = value,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: sortedLetters.length,
              itemBuilder: (context, sectionIndex) {
                final letter = sortedLetters[sectionIndex];
                final sectionFriends = grouped[letter]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ZapSectionHeader(title: letter),
                    ...sectionFriends.map((friend) {
                      final name = _friendLabel(friend);
                      return ZapListTile(
                        leading: ZapAvatar(
                          initials: name.substring(0, 1),
                          size: 40,
                          statusColor: friend.isOnline.value
                              ? ZapTokens.signalGreen
                              : null,
                        ),
                        title: name,
                        subtitle: friend.friendEmail,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ZapButton(
                              label: 'Send',
                              variant: ZapButtonVariant.ghost,
                              compact: true,
                              onTap: () {
                                // Reserved for send-files shortcut.
                              },
                            ),
                            PopupMenuButton<String>(
                              icon: const Icon(
                                LucideIcons.moreVertical,
                                size: 20,
                              ),
                              onSelected: (val) {
                                if (val == 'remove') {
                                  controller.removeFriend(friend);
                                } else if (val == 'favorite') {
                                  controller.toggleFavorite(friend);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'favorite',
                                  child: Text(
                                    friend.isFavorite
                                        ? 'Unfavorite'
                                        : 'Favorite',
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'remove',
                                  child: Text(
                                    'Remove Friend',
                                    style: TextStyle(
                                      color: ZapTokens.signalRose,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),
        ],
      );
    });
  }
}
