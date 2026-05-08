import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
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

class InitialBinding extends AppModule {
  @override
  void dependencies() {
    AppResources.put<FirebaseDatabase>(FirebaseDatabase.instance, permanent: true);
    AppResources.put(SecureStorageService(), permanent: true);
    AppResources.put(SensitiveDataCipherService(), permanent: true);
    AppResources.put(EncryptedLocalStorageService(), permanent: true);

    AppResources.put(AuthService(), permanent: true);
    if (!AppResources.isRegistered<ThemeSettingsState>()) {
      AppResources.put(ThemeSettingsState(), permanent: true);
    }

    AppResources.put(OnboardingService(), permanent: true);
    AppResources.put(PermissionService(), permanent: true);
    if (!AppResources.isRegistered<LocaleService>()) {
      AppResources.put(LocaleService(), permanent: true);
    }
    final shorebird = AppResources.put(ShorebirdService(), permanent: true);
    AppResources.put(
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
