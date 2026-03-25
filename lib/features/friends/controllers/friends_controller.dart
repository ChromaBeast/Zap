import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/models/shareable_file.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/utils/platform_file_dedupe.dart';
import 'package:unishare_app/core/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';

class FriendsController extends GetxController {
  final FriendsService _friendsService = Get.find<FriendsService>();

  RxList<Friend> get friends => _friendsService.friends;
  RxList<FriendRequest> get incomingRequests =>
      _friendsService.incomingRequests;
  RxList<FriendRequest> get outgoingRequests =>
      _friendsService.outgoingRequests;
  bool get isLoading => _friendsService.isLoading;

  final emailController = TextEditingController();
  final isProcessing = false.obs;

  Future<void> activate() async {
    await _friendsService.loadCachedFriends();
    _friendsService.ensureListening();
  }

  void deactivate() {
    _friendsService.stopListening();
  }

  Future<void> sendFriendRequest() async {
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
      isProcessing.value = true;
      await _friendsService.sendFriendRequest(email);
      emailController.clear();
      Get.back(); // Close add friend screen
    } catch (e) {
      AppToast.error(e.toString());
    } finally {
      isProcessing.value = false;
    }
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
    final confirmed = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Remove Friend',
        contentText:
            'Are you sure you want to remove ${friend.friendDisplayName}?',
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
      withReadStream: kIsWeb, // Required on web — bytes/path are null otherwise
    );
    if (result == null || result.files.isEmpty) return;
    final files = uniquePlatformFiles(result.files);
    if (files.isEmpty) return;

    final friendShare = Get.find<FriendShareController>();
    final label = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    final shareableFiles = files
        .map(ShareableFile.fromPlatformFile)
        .toList(growable: false);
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
