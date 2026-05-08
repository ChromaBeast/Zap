import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

class MainShellState extends AppFeatureState {
  static const homeIndex = 0;
  static const radarIndex = 1;
  static const friendsIndex = 2;
  static const historyIndex = 3;
  static final NullableAppSignal<MainShellState> _readyController = NullableAppSignal<MainShellState>();

  final _selectedIndex = 0.signal;
  final navBadges = const NavBadgeState().signal;
  final List<AppSubscription> _badgeAppSubscriptions = [];

  int get selectedIndex => _selectedIndex.value;

  static Future<MainShellState?> waitUntilReady(Duration timeout) async {
    final existing = _readyController.value;
    if (existing != null) return existing;
    try {
      return await _readyController.stream
          .firstWhere((controller) => controller != null)
          .timeout(timeout);
    } catch (_) {
      return _readyController.value;
    }
  }

  @override
  void onInit() {
    super.onInit();
    _readyController.value = this;
    _bindBadges();
  }

  @override
  void onClose() {
    for (final worker in _badgeAppSubscriptions) {
      worker.dispose();
    }
    _badgeAppSubscriptions.clear();
    if (identical(_readyController.value, this)) {
      _readyController.value = null;
    }
    super.onClose();
  }

  void changeIndex(int index) {
    final nextIndex = index < homeIndex
        ? homeIndex
        : index > historyIndex
            ? historyIndex
            : index;
    _selectedIndex.value = nextIndex;
  }

  void showHome() => changeIndex(homeIndex);

  void showRadar() => changeIndex(radarIndex);

  void showFriends() => changeIndex(friendsIndex);

  void showHistory() => changeIndex(historyIndex);

  void _bindBadges() {
    if (AppResources.isRegistered<FriendsService>()) {
      final service = AppResources.find<FriendsService>();
      _badgeAppSubscriptions.add(
        listenSignal<List<dynamic>>(service.incomingRequests, (_) => _refreshBadges()),
      );
    }
    if (AppResources.isRegistered<TransferRequestService>()) {
      final service = AppResources.find<TransferRequestService>();
      _badgeAppSubscriptions.add(
        listenSignal<List<dynamic>>(service.incomingRequests, (_) => _refreshBadges()),
      );
    }
    if (AppResources.isRegistered<LocalNearbyService>()) {
      final service = AppResources.find<LocalNearbyService>();
      _badgeAppSubscriptions.add(
        listenSignal<List<dynamic>>(service.activeTransfers, (_) => _refreshBadges()),
      );
    }
    _refreshBadges();
  }

  void _refreshBadges() {
    final friendsRequests = AppResources.isRegistered<FriendsService>()
        ? AppResources.find<FriendsService>().incomingRequests.length
        : 0;
    final transferRequests = AppResources.isRegistered<TransferRequestService>()
        ? AppResources.find<TransferRequestService>().incomingRequests.length
        : 0;

    int attentionTransfers = 0;
    if (AppResources.isRegistered<LocalNearbyService>()) {
      attentionTransfers += AppResources.find<LocalNearbyService>()
          .activeTransfers
          .where((transfer) {
            final status = transfer.status.toLowerCase();
            return (status.contains('failed') ||
                    status.contains('cancelled') ||
                    status.contains('timed out') ||
                    status.contains('timeout')) &&
                transfer.progress < 1;
          })
          .length;
    }

    navBadges.value = NavBadgeState(
      friendsRequests: friendsRequests,
      transferRequests: transferRequests,
      attentionTransfers: attentionTransfers,
    );
  }
}
