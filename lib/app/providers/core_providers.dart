import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_storage/get_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/app_update/app_update_action_executor.dart';
import 'package:zap/shared/services/system/app_update/app_update_config_source.dart';
import 'package:zap/shared/services/system/app_update/app_update_coordinator.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

part 'core_providers.g.dart';

T registeredAppResource<T extends Object>(T Function() create) {
  if (Zap.isRegistered<T>()) {
    return Zap.find<T>();
  }
  return Zap.put<T>(create(), permanent: true);
}

@Riverpod(keepAlive: true)
GetStorage appStorage(Ref ref) {
  return GetStorage();
}

@Riverpod(keepAlive: true)
FirebaseDatabase firebaseDatabase(Ref ref) {
  return registeredAppResource<FirebaseDatabase>(
      () => FirebaseDatabase.instance);
}

@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(Ref ref) {
  final service =
      registeredAppResource<SecureStorageService>(SecureStorageService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
SensitiveDataCipherService sensitiveDataCipherService(Ref ref) {
  final service = registeredAppResource<SensitiveDataCipherService>(
    SensitiveDataCipherService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
EncryptedLocalStorageService encryptedLocalStorageService(Ref ref) {
  final service = registeredAppResource<EncryptedLocalStorageService>(
    EncryptedLocalStorageService.new,
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) {
  final service = registeredAppResource<AuthService>(AuthService.new);
  ref.onDispose(service.onClose);
  return service;
}

@riverpod
Stream<User?> authUserChanges(Ref ref) {
  return ref.watch(authServiceProvider).userChanges;
}

@Riverpod(keepAlive: true)
ThemeSettingsState themeSettings(Ref ref) {
  final state = registeredAppResource<ThemeSettingsState>(
    () => ThemeSettingsState(storage: ref.watch(appStorageProvider)),
  );
  ref.onDispose(state.onClose);
  return state;
}

@Riverpod(keepAlive: true)
LocaleService localeService(Ref ref) {
  final service = registeredAppResource<LocaleService>(
    () => LocaleService(storage: ref.watch(appStorageProvider)),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
OnboardingService onboardingService(Ref ref) {
  final service = registeredAppResource<OnboardingService>(
    () => OnboardingService(storage: ref.watch(appStorageProvider)),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) {
  final service =
      registeredAppResource<PermissionService>(PermissionService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
ShorebirdService shorebirdService(Ref ref) {
  final service = registeredAppResource<ShorebirdService>(ShorebirdService.new);
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
AppUpdateService appUpdateService(Ref ref) {
  final shorebird = ref.watch(shorebirdServiceProvider);
  final service = registeredAppResource<AppUpdateService>(
    () => AppUpdateService(
      coordinator: AppUpdateCoordinator(
        configSource: FirebaseRemoteConfigAppUpdateConfigSource(),
        shorebirdService: shorebird,
        actionExecutor: PlatformAppUpdateActionExecutor(
          shorebirdService: shorebird,
        ),
      ),
    ),
  );
  ref.onDispose(service.onClose);
  return service;
}

@Riverpod(keepAlive: true)
void coreServices(Ref ref) {
  ref
    ..watch(authServiceProvider)
    ..watch(themeSettingsProvider)
    ..watch(localeServiceProvider)
    ..watch(onboardingServiceProvider);
}

@Riverpod(keepAlive: true)
void deferredCoreServices(Ref ref) {
  ref
    ..watch(firebaseDatabaseProvider)
    ..watch(secureStorageServiceProvider)
    ..watch(sensitiveDataCipherServiceProvider)
    ..watch(encryptedLocalStorageServiceProvider)
    ..watch(permissionServiceProvider)
    ..watch(shorebirdServiceProvider)
    ..watch(appUpdateServiceProvider);
}
