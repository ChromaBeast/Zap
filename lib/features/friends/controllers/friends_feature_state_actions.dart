part of 'friends_feature_state.dart';

extension FriendsFeatureStateActions on FriendsFeatureState {
  Future<void> removeFriend(Friend friend) async {
    final label = friend.friendDisplayName.trim().isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final confirmed = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: AppCopy.text('ui1b6055cb'),
        contentText: AppCopy.text('uie3423280', [(label).toString()]),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(result: false),
        primaryLabel: AppCopy.text('ui21a5901d'),
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Zap.back(result: true),
      ),
    );

    if (confirmed == true) {
      try {
        isProcessing.value = true;
        await _friendsService.removeFriend(friend);
      } catch (e) {
        AppToast.error(ErrorFeedbackMapper.toastDetail(e));
      } finally {
        isProcessing.value = false;
      }
    }
  }

  Future<void> blockFriend(Friend friend) async {
    await _confirmAndBlock(
      targetUserId: friend.friendUserId,
      email: friend.friendEmail,
      displayName: friend.friendDisplayName,
      label: friend.friendDisplayName.trim().isNotEmpty
          ? friend.friendDisplayName
          : friend.friendEmail,
    );
  }

  Future<void> blockRequester(FriendRequest request) async {
    final label = request.fromDisplayName.trim().isNotEmpty
        ? request.fromDisplayName
        : request.fromEmail;
    await _confirmAndBlock(
      targetUserId: request.fromUserId,
      email: request.fromEmail,
      displayName: request.fromDisplayName,
      label: label,
    );
  }

  Future<void> blockSearchResult() async {
    final result = searchResult.value;
    final targetUserId = result?.userId;
    if (result == null || targetUserId == null || targetUserId.isEmpty) {
      return;
    }

    await _confirmAndBlock(
      targetUserId: targetUserId,
      email: result.email,
      displayName: result.displayName,
      label: result.primaryLabel,
    );
    searchResult.value = FriendSearchResult(
      kind: FriendSearchKind.invite,
      email: result.email,
    );
  }

  Future<void> toggleFavorite(Friend friend) async {
    try {
      await _friendsService.toggleFavorite(friend);
    } catch (e) {
      AppToast.error(ErrorFeedbackMapper.toastDetail(e));
    }
  }

  Future<void> _confirmAndBlock({
    required String targetUserId,
    required String email,
    required String displayName,
    required String label,
  }) async {
    final confirmed = await Zap.dialog<bool>(
      AppConfirmDialog(
        icon: LucideIcons.user_minus,
        titleText: AppCopy.text('ui690f1139'),
        contentText: AppCopy.text('ui36189d23', [(label).toString()]),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(result: false),
        primaryLabel: AppCopy.text('uibd074002'),
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Zap.back(result: true),
      ),
    );
    if (confirmed != true) return;

    try {
      isProcessing.value = true;
      await _friendsService.blockUser(
        targetUserId: targetUserId,
        email: email,
        displayName: displayName,
      );
    } catch (e) {
      AppToast.error(AppCopy.text('uib0a2dbb9'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
