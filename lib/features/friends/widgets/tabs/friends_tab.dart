import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/friends/widgets/tiles/friend_list_tile.dart';
import 'package:zap/features/friends/widgets/tiles/friend_tile_components.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_sheet.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show ResponsiveContent, appContentMaxWidth;

/// Search + Online / Offline grouped friend cards (Figma Friends / List).
class FriendsTab extends StatelessWidget {
  final FriendsFeatureState controller;
  final double bottomPadding;
  final double horizontalPadding;

  /// Desktop split: highlight and select in place instead of opening a sheet.
  final String? selectedFriendId;
  final ValueChanged<Friend>? onSelect;
  final VoidCallback? onAddFriend;

  const FriendsTab({
    super.key,
    required this.controller,
    this.bottomPadding = 104.0,
    this.horizontalPadding = AppTokens.space16,
    this.selectedFriendId,
    this.onSelect,
    this.onAddFriend,
  });

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final list = controller.friends;
      if (controller.isLoading) {
        return Center(
          child: Semantics(
            label: AppCopy.text('uic4e2f181'),
            liveRegion: true,
            child: const AppProgressIndicator(),
          ),
        );
      }

      if (list.isEmpty) {
        return _FriendsEmptyState(
          onAddFriend: onAddFriend,
          onSelect: onSelect,
          horizontalPadding: horizontalPadding,
          bottomPadding: bottomPadding,
        );
      }

      final friends = sortFriends(list, query: controller.listQuery.value);
      final online = friends.where((f) => f.isOnline.value).toList();
      final offline = friends.where((f) => !f.isOnline.value).toList();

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
                    padding: EdgeInsets.fromLTRB(
                        horizontalPadding, 4, horizontalPadding, 0),
                    child: AppSearchBar(
                      hint: AppCopy.text('ui67624834'),
                      onChanged: (value) => controller.listQuery.value = value,
                    ),
                  ),
                  Expanded(
                    child: friends.isEmpty
                        ? AppEmptyState(
                            title: AppCopy.text('uid29421ef'),
                            subtitle: AppCopy.text('uic7dd223e'),
                            iconData: LucideIcons.search,
                          )
                        : _groupedList(online, offline),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _groupedList(List<Friend> online, List<Friend> offline) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
          horizontalPadding, 4, horizontalPadding, bottomPadding),
      children: [
        if (online.isNotEmpty) ...[
          FriendSectionLabel(
            text: '${AppCopy.text('uibc3b88aa')} · '
                '${online.length}',
          ),
          _FriendGroup(
            items: online,
            selectedFriendId: selectedFriendId,
            onSelect: onSelect,
            controller: controller,
          ),
        ],
        if (offline.isNotEmpty) ...[
          FriendSectionLabel(
            text: '${AppCopy.text('uic47c37c8')} · '
                '${offline.length}',
          ),
          _FriendGroup(
            items: offline,
            offlineSection: true,
            selectedFriendId: selectedFriendId,
            onSelect: onSelect,
            controller: controller,
          ),
        ],
      ],
    );
  }
}

/// Favorites first, then online, then by name / email. Filters by [query].
List<Friend> sortFriends(Iterable<Friend> friends, {required String query}) {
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

class _FriendTile extends StatelessWidget {
  const _FriendTile({
    required this.friend,
    required this.selectedFriendId,
    required this.onSelect,
    required this.controller,
    this.showOfflineStatus = true,
  });

  final bool showOfflineStatus;
  final Friend friend;
  final String? selectedFriendId;
  final void Function(Friend)? onSelect;
  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    return FriendListTile(
      friend: friend,
      selected: friend.id == selectedFriendId,
      showOfflineStatus: showOfflineStatus,
      onTap: onSelect != null
          ? () => onSelect!(friend)
          : () => FriendDetailSheet.show(context, friend, controller),
      onSend: () => controller.sendFileToFriend(friend),
      onRemove: () => controller.removeFriend(friend),
      onToggleFavorite: () => controller.toggleFavorite(friend),
    );
  }
}

class _FriendGroup extends StatelessWidget {
  const _FriendGroup({
    required this.items,
    required this.selectedFriendId,
    required this.onSelect,
    required this.controller,
    this.offlineSection = false,
  });

  final bool offlineSection;
  final List<Friend> items;
  final String? selectedFriendId;
  final void Function(Friend)? onSelect;
  final FriendsFeatureState controller;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final friend in items)
        _FriendTile(
          friend: friend,
          showOfflineStatus: !offlineSection,
          selectedFriendId: selectedFriendId,
          onSelect: onSelect,
          controller: controller,
        )
    ];
    return onSelect != null
        ? Column(children: tiles)
        : FriendGroupCard(children: tiles);
  }
}

class _FriendsEmptyState extends StatelessWidget {
  const _FriendsEmptyState({
    required this.onAddFriend,
    required this.onSelect,
    required this.horizontalPadding,
    required this.bottomPadding,
  });

  final void Function()? onAddFriend;
  final void Function(Friend)? onSelect;
  final double horizontalPadding;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final empty = ResponsiveContent(
      child: AppEmptyState(
        icon: const FriendEmptyIcon(icon: LucideIcons.users),
        headline: AppCopy.text('uiAddFirstFriend'),
        subtext: AppCopy.text('uiAddFirstFriendBody'),
        actionLabel: AppCopy.text('ui6a7bbb34'),
        onAction: onAddFriend ?? () => context.push(AppRoutes.addFriend),
      ),
    );
    // Phones also offer the QR routes, which pair without searching.
    if (onSelect != null) return empty;
    return Column(
      children: [
        Expanded(child: empty),
        Padding(
          padding: EdgeInsets.fromLTRB(
              horizontalPadding, 0, horizontalPadding, bottomPadding),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: AppCopy.text('ui334aaf1b'),
                  icon: LucideIcons.scan_line,
                  variant: AppButtonVariant.secondary,
                  compact: true,
                  onTap: () => context.push(AppRoutes.scanQr),
                ),
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: AppButton(
                  label: AppCopy.text('uic4e23f84'),
                  icon: LucideIcons.qr_code,
                  variant: AppButtonVariant.secondary,
                  compact: true,
                  onTap: () => context.push(AppRoutes.showQr),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
