import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';

class FriendsBinding extends AppModule {
  @override
  void dependencies() {
    if (!Zap.isRegistered<FriendsService>()) {
      Zap.lazyPut<FriendsService>(() => FriendsService());
    }
    if (!Zap.isRegistered<FriendsFeatureState>()) {
      Zap.lazyPut<FriendsFeatureState>(() => FriendsFeatureState());
    }
  }
}
