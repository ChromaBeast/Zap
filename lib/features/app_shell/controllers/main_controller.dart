import 'package:get/get.dart';

class MainController extends GetxController {
  static const homeIndex = 0;
  static const radarIndex = 1;
  static const friendsIndex = 2;
  static const historyIndex = 3;
  static final Rxn<MainController> _readyController = Rxn<MainController>();

  final _selectedIndex = 0.obs;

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
  }

  @override
  void onClose() {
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
}
