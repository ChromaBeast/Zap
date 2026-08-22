part of 'friends_feature_state.dart';

extension FriendsFeatureStateSharing on FriendsFeatureState {
  Future<void> sendInvite() async {
    final result = searchResult.value;
    final email = result?.email.trim().isNotEmpty == true
        ? result!.email.trim()
        : emailController.text.trim();
    if (!AppUtils.isEmail(email)) {
      AppToast.error('Enter a valid email first');
      return;
    }

    try {
      isInviting.value = true;
      await _friendsService.recordInvite(email);
      await SharePlus.instance.share(
        ShareParams(
          subject: 'Join me on Zap',
          text:
              'Join me on Zap so we can share files directly between our devices.\n\nUse this email when you sign up: $email',
        ),
      );
      AppToast.success('Invite is ready to share');
    } catch (e) {
      AppToast.error('Could not prepare invite',
          detail: FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isInviting.value = false;
    }
  }

  Future<void> scanPersonQr() async {
    final qrManager = QRModuleManager.to;
    final raw = await qrManager.scanQRCode();
    if (raw == null || raw.isEmpty) return;

    final person = qrManager.parsePersonTarget(raw);
    if (person == null) {
      AppToast.error('Scan a Zap contact QR code');
      return;
    }

    try {
      isProcessing.value = true;
      await _friendsService.sendFriendRequestToIdentity(
        targetUserId: person.uid,
        email: person.email,
        displayName: person.displayName,
      );
      emailController.text = person.email;
      searchResult.value = FriendSearchResult(
        kind: FriendSearchKind.found,
        email: person.email,
        userId: person.uid,
        displayName: person.displayName,
        relationship: FriendRelationshipState.outgoingRequest,
      );
    } catch (e) {
      AppToast.error(FriendsSearchHelper.friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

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
