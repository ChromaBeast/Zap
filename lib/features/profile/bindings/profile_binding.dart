import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';

class ProfileBinding extends AppModule {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
    AppResources.lazyPut<ProfileFeatureState>(() => ProfileFeatureState());
    AppResources.lazyPut<AccountDeletionService>(() => AccountDeletionService());
    AppResources.lazyPut<UserDataExportService>(() => UserDataExportService());
  }
}
