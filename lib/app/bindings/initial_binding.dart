import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:zap/app/theme/theme_controller.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_action_executor.dart';
import 'package:zap/shared/services/system/app_update/app_update_config_source.dart';
import 'package:zap/shared/services/system/app_update/app_update_coordinator.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);
    Get.put(SecureStorageService(), permanent: true);
    Get.put(SensitiveDataCipherService(), permanent: true);
    Get.put(EncryptedLocalStorageService(), permanent: true);

    Get.put(AuthService(), permanent: true);
    if (!Get.isRegistered<ThemeController>()) {
      Get.put(ThemeController(), permanent: true);
    }

    Get.put(OnboardingService(), permanent: true);
    Get.put(PermissionService(), permanent: true);
    if (!Get.isRegistered<LocaleService>()) {
      Get.put(LocaleService(), permanent: true);
    }
    final shorebird = Get.put(ShorebirdService(), permanent: true);
    Get.put(
      AppUpdateService(
        coordinator: AppUpdateCoordinator(
          configSource: FirebaseRemoteConfigAppUpdateConfigSource(),
          shorebirdService: shorebird,
          actionExecutor: PlatformAppUpdateActionExecutor(
            shorebirdService: shorebird,
          ),
        ),
      ),
      permanent: true,
    );
  }
}
