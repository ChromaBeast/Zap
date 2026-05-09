import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/friend_share/controllers/friend_share_workflow.dart';
import 'package:zap/features/transfers/friend_share/services/friend_share_runtime_service.dart';

class FriendShareBinding extends AppModule {
  @override
  void dependencies() {
    if (!Zap.isRegistered<FriendShareRuntimeService>()) {
      Zap.lazyPut<FriendShareRuntimeService>(() => FriendShareRuntimeService());
    }
    if (!Zap.isRegistered<FriendShareWorkflow>()) {
      Zap.lazyPut<FriendShareWorkflow>(() => FriendShareWorkflow());
    }
  }
}
