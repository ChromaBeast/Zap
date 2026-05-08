import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';

class FriendsBinding extends AppModule {
  @override
  void dependencies() {
    if (!AppResources.isRegistered<FriendsService>()) {
      AppResources.lazyPut<FriendsService>(() => FriendsService());
    }
    if (!AppResources.isRegistered<FriendsFeatureState>()) {
      AppResources.lazyPut<FriendsFeatureState>(() => FriendsFeatureState());
    }
  }
}
