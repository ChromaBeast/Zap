import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/friends_service.dart';

class FriendsController extends GetxController {
  final FriendsService _friendsService = Get.find<FriendsService>();

  RxList get friends => _friendsService.friends;
  RxList get incomingRequests => _friendsService.incomingRequests;
  RxList get outgoingRequests => _friendsService.outgoingRequests;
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

  Future<void> acceptRequest(dynamic request) async {
    try {
      isProcessing.value = true;
      await _friendsService.acceptFriendRequest(request);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> rejectRequest(dynamic request) async {
    try {
      isProcessing.value = true;
      await _friendsService.rejectFriendRequest(request);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isProcessing.value = false;
    }
  }

  Future<void> removeFriend(dynamic friend, String friendName) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Remove Friend'),
        content: Text('Are you sure you want to remove $friendName?'),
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

  Future<void> toggleFavorite(dynamic friend) async {
    try {
      await _friendsService.toggleFavorite(friend);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}
