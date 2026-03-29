import 'package:get/get.dart';

class MainController extends GetxController {
  static const homeIndex = 0;
  static const friendsIndex = 1;
  static const historyIndex = 2;

  final _selectedIndex = 0.obs;

  int get selectedIndex => _selectedIndex.value;

  void changeIndex(int index) {
    final nextIndex = index < homeIndex
        ? homeIndex
        : index > historyIndex
            ? historyIndex
            : index;
    _selectedIndex.value = nextIndex;
  }

  void showHome() => changeIndex(homeIndex);

  void showFriends() => changeIndex(friendsIndex);

  void showHistory() => changeIndex(historyIndex);
}
