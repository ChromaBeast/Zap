import 'package:get/get.dart';
import 'package:zap/app/bindings/authenticated_session_binding.dart';
import 'package:zap/features/profile/controllers/profile_controller.dart';
import 'package:zap/features/profile/services/account_deletion_service.dart';
import 'package:zap/features/profile/services/user_data_export_service.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    AuthenticatedSessionBinding().dependencies();
    Get.lazyPut<ProfileController>(() => ProfileController());
    Get.lazyPut<AccountDeletionService>(() => AccountDeletionService());
    Get.lazyPut<UserDataExportService>(() => UserDataExportService());
  }
}
