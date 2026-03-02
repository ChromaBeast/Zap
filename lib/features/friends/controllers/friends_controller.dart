import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/friends_service.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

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

  Future<void> sendFriendRequest() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      Get.snackbar('Error', 'Please enter an email address');
      return;
    }

    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email address');
      return;
    }

    try {
      isProcessing.value = true;
      await _friendsService.sendFriendRequest(email);
      emailController.clear();
      Get.back(); // Close add friend screen
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> acceptRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.acceptFriendRequest(request);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> rejectRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.rejectFriendRequest(request);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> cancelOutgoingRequest(FriendRequest request) async {
    try {
      isProcessing.value = true;
      await _friendsService.cancelFriendRequest(request);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> removeFriend(Friend friend) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Remove Friend'),
        content: Text(
            'Are you sure you want to remove ${friend.friendDisplayName}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Remove', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        isProcessing.value = true;
        await _friendsService.removeFriend(friend);
      } catch (e) {
        Get.snackbar('Error', e.toString());
      } finally {
        isProcessing.value = false;
      }
    }
  }

  Future<void> toggleFavorite(Friend friend) async {
    try {
      await _friendsService.toggleFavorite(friend);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  /// Pick files and send to a friend via WebRTC.
  /// Warns if friend appears offline (presence may be stale) but still attempts.
  Future<void> sendFileToFriend(Friend friend) async {
    if (!friend.isOnline) {
      Get.snackbar(
        'Friend May Be Offline',
        '${friend.friendDisplayName} appears offline. Sending request anyway.',
        duration: const Duration(seconds: 3),
      );
    }

    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      withReadStream: kIsWeb, // Required on web — bytes/path are null otherwise
    );
    if (result == null || result.files.isEmpty) return;

    final remoteShare = Get.find<RemoteShareController>();
    for (final file in result.files) {
      await remoteShare.initiateUserTransfer(file, friend.friendUserId);
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
