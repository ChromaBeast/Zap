import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/friends/models/friend_discovery_models.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/models/friend_request_model.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:unishare_app/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';
import 'package:unishare_app/shared/utils/platform_file_dedupe.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';

part 'friends_controller_actions.dart';
part 'friends_controller_requests.dart';
part 'friends_controller_sharing.dart';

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

  @override
  void onInit() {
    super.onInit();
    unawaited(activate());
  }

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
      AppToast.error(
        'Could not search right now',
        detail: _friendErrorMessage(e),
      );
    } finally {
      isSearching.value = false;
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

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }
}

String _friendErrorMessage(Object error) {
  if (error is FirebaseFunctionsException) {
    final message = error.message?.trim();
    if (message != null && message.isNotEmpty) {
      return message;
    }
  }

  final raw = error.toString().trim();
  const exceptionPrefix = 'Exception: ';
  if (raw.startsWith(exceptionPrefix)) {
    return raw.substring(exceptionPrefix.length).trim();
  }
  return raw;
}
