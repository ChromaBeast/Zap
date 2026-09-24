part of 'friends_feature_state.dart';

extension FriendsFeatureStateSharing on FriendsFeatureState {
  Future<void> sendFileToFriend(Friend friend) async {
    final result = await FilePicker.pickFiles();
    if (result.isEmpty) return;
    final shareableFiles = await ShareableFile.fromPlatformFiles(result);
    final files = uniqueShareableFiles(shareableFiles);
    if (files.isEmpty) return;

    final label = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    unawaited(Zap.find<FriendShareRuntimeService>().queueSendBatch(
      files,
      friend.friendUserId,
      friendName: label,
    ));
  }
}
