import 'package:get/get.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

class MainController extends GetxController {
  static const homeIndex = 0;
  static const radarIndex = 1;
  static const friendsIndex = 2;
  static const historyIndex = 3;
  static final Rxn<MainController> _readyController = Rxn<MainController>();

  final _selectedIndex = 0.obs;
  final navBadges = const NavBadgeState().obs;
  final List<Worker> _badgeWorkers = [];

  int get selectedIndex => _selectedIndex.value;

  static Future<MainController?> waitUntilReady(Duration timeout) async {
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
    for (final worker in _badgeWorkers) {
      worker.dispose();
    }
    _badgeWorkers.clear();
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
    if (Get.isRegistered<FriendsService>()) {
      final service = Get.find<FriendsService>();
      _badgeWorkers.add(
        ever<List<dynamic>>(service.incomingRequests, (_) => _refreshBadges()),
      );
    }
    if (Get.isRegistered<TransferRequestService>()) {
      final service = Get.find<TransferRequestService>();
      _badgeWorkers.add(
        ever<List<dynamic>>(service.incomingRequests, (_) => _refreshBadges()),
      );
    }
    if (Get.isRegistered<LocalNearbyService>()) {
      final service = Get.find<LocalNearbyService>();
      _badgeWorkers.add(
        ever<List<dynamic>>(service.activeTransfers, (_) => _refreshBadges()),
      );
    }
    _refreshBadges();
  }

  void _refreshBadges() {
    final friendsRequests = Get.isRegistered<FriendsService>()
        ? Get.find<FriendsService>().incomingRequests.length
        : 0;
    final transferRequests = Get.isRegistered<TransferRequestService>()
        ? Get.find<TransferRequestService>().incomingRequests.length
        : 0;

    int attentionTransfers = 0;
    if (Get.isRegistered<LocalNearbyService>()) {
      attentionTransfers += Get.find<LocalNearbyService>()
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
