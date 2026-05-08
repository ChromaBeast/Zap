import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';

class HistoryBinding extends AppModule {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
    if (!AppResources.isRegistered<HistoryService>()) {
      AppResources.lazyPut<HistoryService>(() => HistoryService());
    }
    if (!AppResources.isRegistered<HistoryFeatureState>()) {
      AppResources.lazyPut<HistoryFeatureState>(() => HistoryFeatureState());
    }
  }
}
