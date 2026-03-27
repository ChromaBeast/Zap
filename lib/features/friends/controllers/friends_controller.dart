import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:unishare_app/core/models/shareable_file.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/services/sharing/qr/qr_module_manager.dart';
import 'package:unishare_app/core/utils/platform_file_dedupe.dart';
import 'package:unishare_app/core/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/friends/models/friend_discovery_models.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';

class FriendsController extends GetxController {
  final FriendsService _friendsService = Get.find<FriendsService>();
  final AuthService _authService = Get.find<AuthService>();

  RxList<Friend> get friends => _friendsService.friends;
  RxList<FriendRequest> get incomingRequests =>
      _friendsService.incomingRequests;
  RxList<FriendRequest> get outgoingRequests =>
      _friendsService.outgoingRequests;
  bool get isLoading => _friendsService.isLoading;

  final emailController = TextEditingController();
  final isProcessing = false.obs;
  final isSearching = false.obs;
  final isInviting = false.obs;
  final searchResult = Rxn<FriendSearchResult>();

  Future<void> activate() async {
    await _friendsService.loadCachedFriends();
    _friendsService.ensureListening();
  }

  void deactivate() {
    _friendsService.stopListening();
  }

  Future<void> searchForPerson() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      AppToast.error('Please enter an email address');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      AppToast.error('Please enter a valid email address');
      return;
    }

    try {
      isSearching.value = true;
      searchResult.value = await _friendsService.findPersonByEmail(email);
    } catch (e) {
      AppToast.error('Could not search right now', detail: e.toString());
    } finally {
      isSearching.value = false;
    }
  }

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
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> sendSearchResultRequest() async {
    final result = searchResult.value;
    if (result == null || !result.canSendRequest) {
      AppToast.info('Search for someone you can add first');
      return;
    }

    final userId = result.userId;
    if (userId == null || userId.isEmpty) return;

    try {
      isProcessing.value = true;
      await _friendsService.sendFriendRequestToIdentity(
        targetUserId: userId,
        email: result.email,
        displayName: result.displayName,
      );
      searchResult.value = result.copyWith(
        relationship: FriendRelationshipState.outgoingRequest,
      );
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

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
      AppToast.error('Could not prepare invite', detail: e.toString());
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
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  String? get contactQrPayload {
    final user = _authService.currentUser;
    final email = user?.email?.trim();
    if (user == null || email == null || email.isEmpty) {
      return null;
    }

    final userDisplayName = user.displayName?.trim();
    final displayName = userDisplayName != null && userDisplayName.isNotEmpty
        ? userDisplayName
        : email.split('@').first;
    return QRModuleManager.to.buildPersonTargetUri(
      uid: user.uid,
      email: email,
      displayName: displayName,
    );
  }

  String get contactQrLabel {
    final user = _authService.currentUser;
    final userDisplayName = user?.displayName?.trim();
    if (userDisplayName != null && userDisplayName.isNotEmpty) {
      return userDisplayName;
    }
    return user?.email?.trim() ?? 'My UniShare Contact';
  }

  Future<void> acceptRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.acceptFriendRequest(request);
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> rejectRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.rejectFriendRequest(request);
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> cancelOutgoingRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.cancelFriendRequest(request);
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> removeFriend(Friend friend) async {
    final label = friend.friendDisplayName.trim().isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final confirmed = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Remove Friend',
        contentText: 'Are you sure you want to remove $label?',
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(result: false),
        primaryLabel: 'Remove',
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Get.back(result: true),
      ),
    );

    if (confirmed == true) {
      try {
        isProcessing.value = true;
        await _friendsService.removeFriend(friend);
      } catch (e) {
        AppToast.error(e.toString());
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

  Future<void> _confirmAndBlock({
    required String targetUserId,
    required String email,
    required String displayName,
    required String label,
  }) async {
    final confirmed = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Block User',
        contentText:
            'Block $label? They will not be able to find you or send new requests.',
        secondaryLabel: 'Cancel',
        onSecondary: () => Get.back(result: false),
        primaryLabel: 'Block',
        primaryFilled: false,
        primaryDestructive: true,
        onPrimary: () => Get.back(result: true),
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
      AppToast.error('Could not block user', detail: e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> toggleFavorite(Friend friend) async {
    try {
      await _friendsService.toggleFavorite(friend);
    } catch (e) {
      AppToast.error(e.toString());
    }
  }

  /// Pick files and send to a friend via WebRTC.
  /// Warns if friend appears offline (presence may be stale) but still attempts.
  Future<void> sendFileToFriend(Friend friend) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withReadStream: kIsWeb,
    );
    if (result == null || result.files.isEmpty) return;
    final files = uniquePlatformFiles(result.files);
    if (files.isEmpty) return;

    final friendShare = Get.find<FriendShareController>();
    final label = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final shareableFiles =
        files.map(ShareableFile.fromPlatformFile).toList(growable: false);
    unawaited(friendShare.queueSendBatch(
      shareableFiles,
      friend.friendUserId,
      friendName: label,
    ));
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
