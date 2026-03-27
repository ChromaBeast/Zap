import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

class TransferControllerWarmupService {
  bool get hasWarmControllers =>
      _hasResolved<LocalShareController>() &&
      _hasResolved<FriendShareController>() &&
      _hasResolved<RemoteShareController>() &&
      _hasResolved<HistoryController>();

  bool _hasResolved<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  void warmControllers() {
    Get.find<LocalShareController>();
    Get.find<FriendShareController>();
    Get.find<RemoteShareController>();
    Get.find<HistoryController>();
  }
}
