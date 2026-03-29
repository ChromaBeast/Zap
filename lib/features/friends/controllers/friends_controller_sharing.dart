part of 'friends_controller.dart';

extension FriendsControllerSharing on FriendsController {
  Future<void> sendInvite() async {
    final result = searchResult.value;
    final email = result?.email.trim().isNotEmpty == true
        ? result!.email.trim()
        : emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      AppToast.error('Enter a valid email first');
      return;
    }

    try {
      isInviting.value = true;
      await _friendsService.recordInvite(email);
      await SharePlus.instance.share(
        ShareParams(
          subject: 'Join me on UniShare',
          text:
              'Join me on UniShare so we can share files directly between our devices.\n\nUse this email when you sign up: $email',
        ),
      );
      AppToast.success('Invite is ready to share');
    } catch (e) {
      AppToast.error('Could not prepare invite',
          detail: _friendErrorMessage(e));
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
      AppToast.error('Scan a UniShare contact QR code');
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
      AppToast.error(_friendErrorMessage(e));
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> sendFileToFriend(Friend friend) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withReadStream: kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;
    final files = uniquePlatformFiles(result.files);
    if (files.isEmpty) return;

    final label = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final shareableFiles =
        files.map(ShareableFile.fromPlatformFile).toList(growable: false);
    unawaited(Get.find<FriendShareRuntimeService>().queueSendBatch(
      shareableFiles,
      friend.friendUserId,
      friendName: label,
    ));
  }
}
