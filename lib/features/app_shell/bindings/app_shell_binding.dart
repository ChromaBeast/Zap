import 'package:get/get.dart';
import 'package:unishare_app/features/app_shell/controllers/main_controller.dart';
import 'package:unishare_app/features/friends/bindings/friends_binding.dart';
import 'package:unishare_app/features/transfers/friend_share/bindings/friend_share_binding.dart';
import 'package:unishare_app/features/transfers/history/bindings/history_binding.dart';
import 'package:unishare_app/features/transfers/local_share/bindings/local_share_binding.dart';
import 'package:unishare_app/features/transfers/remote_share/bindings/remote_share_binding.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';

class AppShellBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<MainController>()) {
      Get.put(MainController(), permanent: true);
    }

    FriendsBinding().dependencies();
    HistoryBinding().dependencies();
    LocalShareBinding().dependencies();
    FriendShareBinding().dependencies();
    RemoteShareBinding().dependencies();

    if (!Get.isRegistered<TransferControllerWarmupService>()) {
      Get.put(TransferControllerWarmupService(), permanent: true);
    }
  }
}
