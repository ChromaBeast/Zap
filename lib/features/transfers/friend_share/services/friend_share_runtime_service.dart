import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';

class FriendShareRuntimeService {
  bool get isControllerAvailable => AppResources.isRegistered<FriendShareWorkflow>();

  Future<void> queueSendBatch(
    List<ShareableFile> files,
    String targetUid, {
    String? friendName,
  }) {
    return AppResources.find<FriendShareWorkflow>().queueSendBatch(
      files,
      targetUid,
      friendName: friendName,
    );
  }
}
