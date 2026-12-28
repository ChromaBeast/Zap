import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'friends_search_helper.dart';
import 'debounced_search_runner.dart';
import 'package:file_picker/file_picker.dart';
import 'package:zap/features/friends/models/friend_discovery_models.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

part 'friends_feature_state_actions.dart';
part 'friends_feature_state_requests.dart';

class FriendsFeatureState extends AppFeatureState {
  final FriendsService _friendsService = Zap.find<FriendsService>();

  AppSignalList<Friend> get friends => _friendsService.friends;
  AppSignalList<FriendRequest> get incomingRequests =>
      _friendsService.incomingRequests;
  AppSignalList<FriendRequest> get outgoingRequests =>
      _friendsService.outgoingRequests;
  bool get isLoading => _friendsService.isLoading;

  final emailController = TextEditingController();
  final isProcessing = false.signal;
  final isSearching = false.signal;
  final searchResult = NullableAppSignal<FriendSearchResult>();
  final searchResults = <FriendSearchResult>[].signal;
  final searchMessage = 'Search by handle or email'.signal;
  final listQuery = ''.signal;
  late final DebouncedSearchRunner<FriendSearchResult> _searchRunner =
      DebouncedSearchRunner<FriendSearchResult>(
    search: _friendsService.searchPeople,
    onClear: () {
      searchResults.clear();
      searchResult.value = null;
    },
    onLoadingChanged: (value) => isSearching.value = value,
    onMessage: (value) => searchMessage.value = value,
    onResults: (results) {
      final ranked = FriendsSearchHelper.rankSearchResults(results)
          .take(10)
          .toList(growable: false);
      searchResults.assignAll(ranked);
      searchResult.value = ranked.firstOrNull;
    },
    onError: (error) => AppToast.error(
      AppCopy.text('ui2c681f6f'),
      detail: FriendsSearchHelper.friendErrorMessage(error),
    ),
  );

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

  void onSearchQueryChanged(String query) {
    _searchRunner.queryChanged(query);
  }

  Future<void> searchForPerson({String? query}) =>
      _searchRunner.searchNow(query ?? emailController.text);

  @override
  void onClose() {
    _searchRunner.dispose();
    emailController.dispose();
    super.onClose();
  }

  /// Accepts the [reviewed] requests that are still pending, and only those:
  /// one that arrives while the confirm dialog is open was never shown.
  Future<void> acceptAllIncomingRequests(
      List<FriendRequest> reviewed) async {
    final pending = _stillPending(reviewed);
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
        AppCopy.text('uifb1ac22a', [
          (pending.length - failed).toString(),
          (pending.length).toString()
        ]),
      );
    } else {
      AppToast.success(
          AppCopy.text('uie843d29a', [(pending.length).toString()]));
    }
  }

  /// Declines the [reviewed] requests that are still pending, and only those:
  /// one that arrives while the confirm dialog is open was never shown.
  Future<void> declineAllIncomingRequests(
      List<FriendRequest> reviewed) async {
    final pending = _stillPending(reviewed);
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
        AppCopy.text('ui2ae1864f', [
          (pending.length - failed).toString(),
          (pending.length).toString()
        ]),
      );
    } else {
      AppToast.success(
          AppCopy.text('ui1d6dd199', [(pending.length).toString()]));
    }
  }

  /// A request withdrawn and sent again has a new time, so it counts as one
  /// the user has not seen.
  List<FriendRequest> _stillPending(List<FriendRequest> reviewed) {
    final liveTimes = {
      for (final request in incomingRequests) request.id: request.createdAt,
    };
    return [
      for (final request in reviewed)
        if (liveTimes[request.id]?.isAtSameMomentAs(request.createdAt) ?? false)
          request,
    ];
  }
}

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
