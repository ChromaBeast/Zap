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
import 'package:zap/shared/services/system/feedback/feedback_sound_service.dart';
import 'package:zap/shared/services/system/onboarding/onboarding_service.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/storage/encrypted_local_storage_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/capability_detector.dart';

part 'core_providers.g.dart';

T registeredAppResource<T extends Object>(Ref ref, T Function() create) {
  if (Zap.isRegistered<T>()) {
    return Zap.find<T>();
  }
  final resource = Zap.put<T>(create(), permanent: true);
  ref.onDispose(() {
    Zap.delete<T>();
  });
  return resource;
}

@Riverpod(keepAlive: true)
GetStorage appStorage(Ref ref) {
  return GetStorage();
}

@Riverpod(keepAlive: true)
FirebaseDatabase firebaseDatabase(Ref ref) {
  return registeredAppResource<FirebaseDatabase>(
      ref, () => FirebaseDatabase.instance);
}

@Riverpod(keepAlive: true)
SecureStorageService secureStorageService(Ref ref) {
  final service = registeredAppResource<SecureStorageService>(
      ref, SecureStorageService.new);
  return service;
}

@Riverpod(keepAlive: true)
SensitiveDataCipherService sensitiveDataCipherService(Ref ref) {
  final service = registeredAppResource<SensitiveDataCipherService>(
    ref,
    SensitiveDataCipherService.new,
  );
  return service;
}

@Riverpod(keepAlive: true)
EncryptedLocalStorageService encryptedLocalStorageService(Ref ref) {
  final service = registeredAppResource<EncryptedLocalStorageService>(
    ref,
    EncryptedLocalStorageService.new,
  );
  return service;
}

@Riverpod(keepAlive: true)
AuthService authService(Ref ref) {
  final service = registeredAppResource<AuthService>(ref, AuthService.new);
  return service;
}

@riverpod
Stream<User?> authUserChanges(Ref ref) {
  return ref.watch(authServiceProvider).userChanges;
}

@Riverpod(keepAlive: true)
ThemeSettingsState themeSettings(Ref ref) {
  final state = registeredAppResource<ThemeSettingsState>(
    ref,
    () => ThemeSettingsState(storage: ref.watch(appStorageProvider)),
  );
  return state;
}

@Riverpod(keepAlive: true)
FeedbackSettingsState feedbackSettings(Ref ref) {
  final state = registeredAppResource<FeedbackSettingsState>(
    ref,
    () => FeedbackSettingsState(storage: ref.watch(appStorageProvider)),
  );
  return state;
}

@Riverpod(keepAlive: true)
LocaleService localeService(Ref ref) {
  final service = registeredAppResource<LocaleService>(
    ref,
    () => LocaleService(storage: ref.watch(appStorageProvider)),
  );
  return service;
}

@Riverpod(keepAlive: true)
OnboardingService onboardingService(Ref ref) {
  final service = registeredAppResource<OnboardingService>(
    ref,
    () => OnboardingService(storage: ref.watch(appStorageProvider)),
  );
  return service;
}

@Riverpod(keepAlive: true)
PermissionService permissionService(Ref ref) {
  final service =
      registeredAppResource<PermissionService>(ref, PermissionService.new);
  return service;
}

@Riverpod(keepAlive: true)
ShorebirdService shorebirdService(Ref ref) {
  final service =
      registeredAppResource<ShorebirdService>(ref, ShorebirdService.new);
  return service;
}

@Riverpod(keepAlive: true)
AppUpdateService appUpdateService(Ref ref) {
  final nativeUpdates = CapabilityDetector.hasNativeUpdateSupport();
  final shorebird = nativeUpdates ? ref.watch(shorebirdServiceProvider) : null;
  final service = registeredAppResource<AppUpdateService>(
    ref,
    () => AppUpdateService(
      coordinator: AppUpdateCoordinator(
        configSource:
            nativeUpdates ? FirebaseRemoteConfigAppUpdateConfigSource() : null,
        shorebirdService: shorebird,
        actionExecutor: shorebird == null
            ? null
            : PlatformAppUpdateActionExecutor(shorebirdService: shorebird),
      ),
    ),
  );
  return service;
}

@Riverpod(keepAlive: true)
void coreServices(Ref ref) {
  ref
    ..watch(authServiceProvider)
    ..watch(themeSettingsProvider)
    ..watch(localeServiceProvider)
    ..watch(onboardingServiceProvider)
    ..watch(secureStorageServiceProvider)
    ..watch(sensitiveDataCipherServiceProvider)
    ..watch(encryptedLocalStorageServiceProvider)
    ..watch(permissionServiceProvider);
}

@Riverpod(keepAlive: true)
void deferredCoreServices(Ref ref) {
  ref.watch(firebaseDatabaseProvider);
  if (CapabilityDetector.hasNativeUpdateSupport()) {
    ref
      ..watch(shorebirdServiceProvider)
      ..watch(appUpdateServiceProvider);
  }
}
