import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/features/friends/widgets/tiles/friend_list_tile.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_sheet.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show
        AppWidthSize,
        ResponsiveContent,
        appWidthSizeFor,
        appContentMaxWidth;

class FriendsTab extends StatelessWidget {
  final FriendsFeatureState controller;
  final double bottomPadding;

  const FriendsTab({
    super.key,
    required this.controller,
    this.bottomPadding = 104.0,
  });

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final list = controller.friends;
      if (controller.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }

      if (list.isEmpty) {
        return ResponsiveContent(
          child: AppEmptyState(
            iconData: Icons.people_outline,
            headline: 'No friends yet',
            subtext: 'Add a friend to start sharing.',
            actionLabel: 'Add Friend',
            onAction: () => context.push(AppRoutes.addFriend),
          ),
        );
      }

      final friends = _sortFriends(
        list,
        query: controller.listQuery.value,
      );

      return LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: appContentMaxWidth(constraints.maxWidth),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
                    child: TextField(
                      onChanged: (value) => controller.listQuery.value = value,
                      decoration: InputDecoration(
                        hintText: 'Search friends',
                        prefixIcon: const Icon(Icons.search_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, inner) {
                        final wide = appWidthSizeFor(inner.maxWidth) !=
                            AppWidthSize.compact;
                        if (!wide) {
                          return ListView.builder(
                            padding:
                                EdgeInsets.fromLTRB(20, 4, 20, bottomPadding),
                            itemCount: friends.length,
                            itemBuilder: (context, index) {
                              final friend = friends[index];
                              return FriendListTile(
                                friend: friend,
                                onTap: () => FriendDetailSheet.show(
                                  context,
                                  friend,
                                  controller,
                                ),
                                onRemove: () => controller.removeFriend(friend),
                                onToggleFavorite: () =>
                                    controller.toggleFavorite(friend),
                              );
                            },
                          );
                        }
                        // Two-column feel on medium/expanded windows; tiles
                        // are width-flexible rows so they reflow safely.
                        return GridView.builder(
                          padding:
                              EdgeInsets.fromLTRB(20, 4, 20, bottomPadding),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 440,
                            mainAxisExtent: 72,
                            crossAxisSpacing: 12,
                          ),
                          itemCount: friends.length,
                          itemBuilder: (context, index) {
                            final friend = friends[index];
                            return FriendListTile(
                              friend: friend,
                              onTap: () => FriendDetailSheet.show(
                                context,
                                friend,
                                controller,
                              ),
                              onRemove: () => controller.removeFriend(friend),
                              onToggleFavorite: () =>
                                  controller.toggleFavorite(friend),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  List<Friend> _sortFriends(
    Iterable<Friend> friends, {
    required String query,
  }) {
    final sorted = friends.toList();
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      sorted.removeWhere((friend) {
        final label = friend.friendDisplayName.trim().isNotEmpty
            ? friend.friendDisplayName
            : friend.friendEmail;
        return !('$label ${friend.friendEmail}'.toLowerCase().contains(q));
      });
    }

    sorted.sort((a, b) {
      final favoriteCompare =
          (b.isFavorite ? 1 : 0).compareTo(a.isFavorite ? 1 : 0);
      if (favoriteCompare != 0) return favoriteCompare;

      final onlineCompare =
          (b.isOnline.value ? 1 : 0).compareTo(a.isOnline.value ? 1 : 0);
      if (onlineCompare != 0) return onlineCompare;

      final nameA = a.friendDisplayName.trim().toLowerCase();
      final nameB = b.friendDisplayName.trim().toLowerCase();
      if (nameA.isNotEmpty && nameB.isNotEmpty) {
        return nameA.compareTo(nameB);
      }
      return a.friendEmail.toLowerCase().compareTo(b.friendEmail.toLowerCase());
    });
    return sorted;
  }
}
