part of 'friends_feature_state.dart';

extension FriendsFeatureStateRequests on FriendsFeatureState {
  Future<void> sendFriendRequest() async {
    final result = searchResult.value;
    final email = emailController.text.trim();
    if (result != null && result.email.toLowerCase() == email.toLowerCase()) {
      await sendSearchResultRequest();
      return;
    }

    try {
      isProcessing.value = true;
      await _friendsService.sendFriendRequest(email);
      searchResult.value = FriendSearchResult(
        kind: FriendSearchKind.found,
        email: email,
        relationship: FriendRelationshipState.outgoingRequest,
      );
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> sendSearchResultRequest([FriendSearchResult? candidate]) async {
    final result = candidate ?? searchResult.value;
    if (result == null || !result.canSendRequest) {
      AppToast.info('Search for someone you can add first');
      return;
    }

    final userId = result.userId;
    final lookupToken = result.lookupToken;
    if ((userId == null || userId.isEmpty) &&
        (lookupToken == null || lookupToken.isEmpty)) {
      return;
    }

    try {
      isProcessing.value = true;
      await _friendsService.sendFriendRequestToIdentity(
        targetUserId: userId,
        email: result.email,
        displayName: result.displayName,
        lookupToken: lookupToken,
      );
      final updated = result.copyWith(
        relationship: FriendRelationshipState.outgoingRequest,
      );
      searchResult.value = updated;
      searchResults.assignAll([
        for (final item in searchResults)
          identical(item, result) ? updated : item,
      ]);
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> acceptRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.acceptFriendRequest(request);
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> rejectRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.rejectFriendRequest(request);
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> cancelOutgoingRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.cancelFriendRequest(request);
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }
}
