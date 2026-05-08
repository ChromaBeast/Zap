import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/platform_file_dedupe.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

part 'friends_feature_state_actions.dart';
part 'friends_feature_state_requests.dart';
part 'friends_feature_state_sharing.dart';

class FriendsFeatureState extends AppFeatureState {
  final FriendsService _friendsService = AppResources.find<FriendsService>();
  final AuthService _authService = AppResources.find<AuthService>();

  AppSignalList<Friend> get friends => _friendsService.friends;
  AppSignalList<FriendRequest> get incomingRequests =>
      _friendsService.incomingRequests;
  AppSignalList<FriendRequest> get outgoingRequests =>
      _friendsService.outgoingRequests;
  bool get isLoading => _friendsService.isLoading;

  final emailController = TextEditingController();
  final isProcessing = false.signal;
  final isSearching = false.signal;
  final isInviting = false.signal;
  final searchResult = NullableAppSignal<FriendSearchResult>();
  final searchResults = <FriendSearchResult>[].signal;
  final discoveryMode = 'email'.signal;
  final listQuery = ''.signal;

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
    final raw = emailController.text.trim();
    if (raw.isEmpty) {
      AppToast.error('Enter an email, username, or invite link');
      return;
    }

    try {
      isSearching.value = true;
      final results = await _resolveDiscoveryResults(raw);
      if (results.isEmpty) {
        AppToast.info('No results found for this query');
      }
      final ranked = _rankSearchResults(results);
      searchResults.assignAll(ranked);
      searchResult.value = ranked.firstOrNull;
    } catch (e) {
      AppToast.error(
        'Could not search right now',
        detail: _friendErrorMessage(e),
      );
    } finally {
      isSearching.value = false;
    }
  }

  Future<List<FriendSearchResult>> _resolveDiscoveryResults(String raw) async {
    final mode = discoveryMode.value;
    if (mode == 'link') {
      final parsed = QRModuleManager.to.parsePersonTarget(raw);
      if (parsed == null) {
        throw Exception('Enter a valid AppResources invite link');
      }
      return [
        FriendSearchResult(
          kind: FriendSearchKind.found,
          email: parsed.email,
          userId: parsed.uid,
          displayName: parsed.displayName,
          canRequest: true,
          canInvite: true,
          acceptsInvites: true,
          relationship: FriendRelationshipState.eligible,
        ),
      ];
    }

    final parsedEmail = _resolveSearchEmail(raw, mode: mode);
    if (parsedEmail == null || !AppUtils.isEmail(parsedEmail)) {
      throw Exception('Enter a valid email address or invite link');
    }
    final found = await _friendsService.findPersonByEmail(parsedEmail);
    return [
      found,
      if (found.kind == FriendSearchKind.invite)
        FriendSearchResult(
          kind: FriendSearchKind.invite,
          email: parsedEmail,
        ),
    ];
  }

  String? _resolveSearchEmail(String input, {required String mode}) {
    final value = input.trim();
    if (value.isEmpty) return null;
    if (AppUtils.isEmail(value)) return value;

    if (mode == 'username') {
      final normalized =
          value.startsWith('@') ? value.substring(1).trim() : value;
      if (normalized.isEmpty) return null;
      if (normalized.contains('@')) return normalized;
      return null;
    }

    if (value.contains('://')) {
      final uri = Uri.tryParse(value);
      final email = uri?.queryParameters['email'];
      if (email != null && email.isNotEmpty) return email.trim();
    }

    if (value.contains('@')) return value;

    return '$value@example.com';
  }

  List<FriendSearchResult> _rankSearchResults(
    Iterable<FriendSearchResult> source,
  ) {
    final list = source.toList(growable: false);
    list.sort((left, right) {
      final leftScore = _scoreSearchResult(left);
      final rightScore = _scoreSearchResult(right);
      if (leftScore != rightScore) return rightScore.compareTo(leftScore);
      return left.primaryLabel
          .trim()
          .toLowerCase()
          .compareTo(right.primaryLabel.trim().toLowerCase());
    });
    return list;
  }

  int _scoreSearchResult(FriendSearchResult item) {
    if (item.canSendRequest) return 4;
    if (item.hasIncomingRequest) return 3;
    if (item.isFriend) return 2;
    if (item.kind == FriendSearchKind.invite) return 1;
    return 0;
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
    return user?.email?.trim() ?? 'My AppResources Contact';
  }

  @override
  void onClose() {
    emailController.dispose();
    super.onClose();
  }

  Future<void> acceptAllIncomingRequests() async {
    final pending = incomingRequests.toList(growable: false);
    if (pending.isEmpty) return;
    isProcessing.value = true;
    var failed = 0;
    for (final request in pending) {
      try {
        await _friendsService.acceptFriendRequest(request);
      } catch (_) {
        failed += 1;
      }
    }
    isProcessing.value = false;
    if (failed > 0) {
      AppToast.info(
        'Accepted ${pending.length - failed}/${pending.length} requests',
      );
    } else {
      AppToast.success('Accepted ${pending.length} requests');
    }
  }

  Future<void> declineAllIncomingRequests() async {
    final pending = incomingRequests.toList(growable: false);
    if (pending.isEmpty) return;
    isProcessing.value = true;
    var failed = 0;
    for (final request in pending) {
      try {
        await _friendsService.rejectFriendRequest(request);
      } catch (_) {
        failed += 1;
      }
    }
    isProcessing.value = false;
    if (failed > 0) {
      AppToast.info(
        'Declined ${pending.length - failed}/${pending.length} requests',
      );
    } else {
      AppToast.success('Declined ${pending.length} requests');
    }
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
