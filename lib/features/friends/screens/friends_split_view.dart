import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/screens/add_friend_screen.dart';
import 'package:zap/features/friends/widgets/friends_header.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_sheet.dart';
import 'package:zap/features/friends/widgets/tabs/friends_tab.dart';
import 'package:zap/features/friends/widgets/tabs/requests_tab.dart';
import 'package:zap/shared/state/zap.dart';

/// Desktop Friends (Figma "Friends list + detail"): list pane on the left,
/// selected friend's details on the right.
class FriendsSplitView extends StatefulWidget {
  const FriendsSplitView({super.key, required this.controller});

  final FriendsFeatureState controller;

  @override
  State<FriendsSplitView> createState() => _FriendsSplitViewState();
}

class _FriendsSplitViewState extends State<FriendsSplitView> {
  String? _selectedId;

  FriendsFeatureState get _controller => widget.controller;

  void _openFindPeople() => showFindPeopleDialog(context, _controller);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 460,
          child: Column(
            children: [
              FriendsHeader(
                controller: _controller,
                compactTitle: true,
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                action: AppButton(
                  label: AppCopy.text('uif955511d'),
                  icon: LucideIcons.user_plus,
                  compact: true,
                  onTap: _openFindPeople,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    AppSignalBuilder(() {
                      final selected = _resolveSelected();
                      return FriendsTab(
                        controller: _controller,
                        bottomPadding: 24,
                        horizontalPadding: 24,
                        selectedFriendId: selected?.id,
                        onSelect: (f) => setState(() => _selectedId = f.id),
                        onAddFriend: _openFindPeople,
                      );
                    }),
                    RequestsTab(
                      controller: _controller,
                      bottomPadding: 24,
                      horizontalPadding: 24,
                      showOutgoing: false,
                    ),
                    RequestsTab(
                      controller: _controller,
                      bottomPadding: 24,
                      horizontalPadding: 24,
                      showIncoming: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: AppTokens.subtleBorderFor(context),
        ),
        Expanded(
          child: AppSignalBuilder(() {
            final friend = _resolveSelected();
            if (friend == null) return const SizedBox.shrink();
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppTokens.space24),
              child: Align(
                alignment: Alignment.topLeft,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: FriendDetailSheet(
                    key: ValueKey(friend.id),
                    friend: friend,
                    controller: _controller,
                    pane: true,
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  /// The selected friend, or the first in list order when the selection is
  /// unset or no longer present (e.g. after removing that friend).
  Friend? _resolveSelected() {
    final friends = _controller.friends;
    if (friends.isEmpty) return null;
    for (final friend in friends) {
      if (friend.id == _selectedId) return friend;
    }
    return sortFriends(friends, query: '').first;
  }
}
