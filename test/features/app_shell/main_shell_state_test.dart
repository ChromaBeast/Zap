import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/friends/models/friend_request_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });
  tearDown(Zap.reset);

  test('navigation clamps indices and convenience actions select their tabs',
      () {
    final shell = Zap.put(MainShellState());
    shell.changeIndex(-100);
    expect(shell.selectedIndex, MainShellState.homeIndex);
    shell.changeIndex(100);
    expect(shell.selectedIndex, MainShellState.historyIndex);
    shell.showFriends();
    expect(shell.selectedIndex, MainShellState.friendsIndex);
    shell.showHome();
    expect(shell.selectedIndex, MainShellState.homeIndex);
    shell.showHistory();
    expect(shell.selectedIndex, MainShellState.historyIndex);
  });

  test('readiness resolves on initialization, and clears after disposal',
      () async {
    final waiting = MainShellState.waitUntilReady(const Duration(seconds: 1));
    final shell = Zap.put(MainShellState());
    expect(await waiting, same(shell));
    expect(await MainShellState.waitUntilReady(Duration.zero), same(shell));
    await Zap.delete<MainShellState>();
    expect(await MainShellState.waitUntilReady(const Duration(milliseconds: 5)),
        isNull);
  });

  test('badges follow requests and unfinished transfers requiring attention',
      () async {
    final friends = Zap.put<FriendsService>(_Friends()) as _Friends;
    final requests = Zap.put<TransferRequestService>(_Requests()) as _Requests;
    final nearby = Zap.put<LocalNearbyService>(_Nearby()) as _Nearby;
    final shell = Zap.put(MainShellState());
    expect(shell.navBadges.value.friendsTabBadge, 0);
    friends.incomingRequests.add(FriendRequest(
      id: 'friend',
      fromUserId: 'friend',
      fromEmail: 'friend@example.com',
      fromDisplayName: 'Friend',
      toUserId: 'me',
      createdAt: DateTime(2026),
    ));
    requests.incomingRequests.add(_Request());
    nearby.activeTransfers.assignAll([
      for (final status in [
        'Failed',
        'Cancelled',
        'Timed out',
        'Timeout',
        'Transferring'
      ])
        ActiveTransfer(
            id: status,
            fileName: 'file.txt',
            status: status,
            progress: .4,
            isDownload: true),
      ActiveTransfer(
          id: 'done',
          fileName: 'done.txt',
          status: 'Failed',
          progress: 1,
          isDownload: false),
    ]);
    await Future<void>.delayed(Duration.zero);
    expect(shell.navBadges.value.friendsTabBadge, 2);
    expect(shell.navBadges.value.historyTabBadge, 4);
    friends.incomingRequests.clear();
    requests.incomingRequests.clear();
    nearby.activeTransfers.clear();
    await Future<void>.delayed(Duration.zero);
    expect(shell.navBadges.value.friendsTabBadge, 0);
    expect(shell.navBadges.value.historyTabBadge, 0);
    await Zap.delete<MainShellState>();
    requests.incomingRequests.add(_Request());
    await Future<void>.delayed(Duration.zero);
    expect(shell.navBadges.value.friendsTabBadge, 0);
  });
}

mixin _Lifecycle on Fake implements Listenable {
  void onInit() {}
  void onClose() {}
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
}

class _Friends extends Fake with _Lifecycle implements FriendsService {
  @override
  final incomingRequests = <FriendRequest>[].signal;
}

class _Requests extends Fake with _Lifecycle implements TransferRequestService {
  @override
  final incomingRequests = <TransferRequest>[].signal;
}

class _Nearby extends Fake with _Lifecycle implements LocalNearbyService {
  @override
  final activeTransfers = <ActiveTransfer>[].signal;
}

class _Request extends Fake implements TransferRequest {}
