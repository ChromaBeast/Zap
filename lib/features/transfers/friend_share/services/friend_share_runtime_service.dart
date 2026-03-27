import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';

class FriendShareRuntimeService {
  bool get isControllerAvailable => Get.isRegistered<FriendShareController>();

  Future<void> queueSendBatch(
    List<ShareableFile> files,
    String targetUid, {
    String? friendName,
  }) {
    return Get.find<FriendShareController>().queueSendBatch(
      files,
      targetUid,
      friendName: friendName,
    );
  }
}
