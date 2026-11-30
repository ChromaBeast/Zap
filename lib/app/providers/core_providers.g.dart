// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'core_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appStorage)
final appStorageProvider = AppStorageProvider._();

final class AppStorageProvider
    extends $FunctionalProvider<GetStorage, GetStorage, GetStorage>
    with $Provider<GetStorage> {
  AppStorageProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appStorageProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appStorageHash();

  @$internal
  @override
  $ProviderElement<GetStorage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetStorage create(Ref ref) {
    return appStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetStorage>(value),
    );
  }
}

String _$appStorageHash() => r'd57150e57e9d0ccb5b572282bb86e2942b90a9a4';

@ProviderFor(firebaseDatabase)
final firebaseDatabaseProvider = FirebaseDatabaseProvider._();

final class FirebaseDatabaseProvider extends $FunctionalProvider<
    FirebaseDatabase,
    FirebaseDatabase,
    FirebaseDatabase> with $Provider<FirebaseDatabase> {
  FirebaseDatabaseProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'firebaseDatabaseProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$firebaseDatabaseHash();

  @$internal
  @override
  $ProviderElement<FirebaseDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FirebaseDatabase create(Ref ref) {
    return firebaseDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FirebaseDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FirebaseDatabase>(value),
    );
  }
}

String _$firebaseDatabaseHash() => r'ddf211789cb05e3d3199aeab36d5aef1639dcfdc';

@ProviderFor(secureStorageService)
final secureStorageServiceProvider = SecureStorageServiceProvider._();

final class SecureStorageServiceProvider extends $FunctionalProvider<
    SecureStorageService,
    SecureStorageService,
    SecureStorageService> with $Provider<SecureStorageService> {
  SecureStorageServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'secureStorageServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$secureStorageServiceHash();

  @$internal
  @override
  $ProviderElement<SecureStorageService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecureStorageService create(Ref ref) {
    return secureStorageService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecureStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecureStorageService>(value),
    );
  }
}

String _$secureStorageServiceHash() =>
    r'9539a2d5605cec13de670265225aa99de9448d7f';

@ProviderFor(sensitiveDataCipherService)
final sensitiveDataCipherServiceProvider =
    SensitiveDataCipherServiceProvider._();

final class SensitiveDataCipherServiceProvider extends $FunctionalProvider<
    SensitiveDataCipherService,
    SensitiveDataCipherService,
    SensitiveDataCipherService> with $Provider<SensitiveDataCipherService> {
  SensitiveDataCipherServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'sensitiveDataCipherServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$sensitiveDataCipherServiceHash();

  @$internal
  @override
  $ProviderElement<SensitiveDataCipherService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SensitiveDataCipherService create(Ref ref) {
    return sensitiveDataCipherService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SensitiveDataCipherService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SensitiveDataCipherService>(value),
    );
  }
}

String _$sensitiveDataCipherServiceHash() =>
    r'3773c15e8dee0b33b9712f3b7682612bd3dca2ad';

@ProviderFor(encryptedLocalStorageService)
final encryptedLocalStorageServiceProvider =
    EncryptedLocalStorageServiceProvider._();

final class EncryptedLocalStorageServiceProvider extends $FunctionalProvider<
    EncryptedLocalStorageService,
    EncryptedLocalStorageService,
    EncryptedLocalStorageService> with $Provider<EncryptedLocalStorageService> {
  EncryptedLocalStorageServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'encryptedLocalStorageServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$encryptedLocalStorageServiceHash();

  @$internal
  @override
  $ProviderElement<EncryptedLocalStorageService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  EncryptedLocalStorageService create(Ref ref) {
    return encryptedLocalStorageService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(EncryptedLocalStorageService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<EncryptedLocalStorageService>(value),
    );
  }
}

String _$encryptedLocalStorageServiceHash() =>
    r'eea8f93ee10030fc978e8c88a9ad584e02d6371e';

@ProviderFor(authService)
final authServiceProvider = AuthServiceProvider._();

final class AuthServiceProvider
    extends $FunctionalProvider<AuthService, AuthService, AuthService>
    with $Provider<AuthService> {
  AuthServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authServiceHash();

  @$internal
  @override
  $ProviderElement<AuthService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthService create(Ref ref) {
    return authService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthService>(value),
    );
  }
}

String _$authServiceHash() => r'3bb17a70016c51b4058d9e026ca9d686a202100b';

@ProviderFor(authUserChanges)
final authUserChangesProvider = AuthUserChangesProvider._();

final class AuthUserChangesProvider
    extends $FunctionalProvider<AsyncValue<User?>, User?, Stream<User?>>
    with $FutureModifier<User?>, $StreamProvider<User?> {
  AuthUserChangesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authUserChangesProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authUserChangesHash();

  @$internal
  @override
  $StreamProviderElement<User?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<User?> create(Ref ref) {
    return authUserChanges(ref);
  }
}

String _$authUserChangesHash() => r'feeef319847003f40bcbcdd62a39f097134a34d0';

@ProviderFor(themeSettings)
final themeSettingsProvider = ThemeSettingsProvider._();

final class ThemeSettingsProvider extends $FunctionalProvider<
    ThemeSettingsState,
    ThemeSettingsState,
    ThemeSettingsState> with $Provider<ThemeSettingsState> {
  ThemeSettingsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'themeSettingsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$themeSettingsHash();

  @$internal
  @override
  $ProviderElement<ThemeSettingsState> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ThemeSettingsState create(Ref ref) {
    return themeSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeSettingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeSettingsState>(value),
    );
  }
}

String _$themeSettingsHash() => r'1f38b7f0a13281cfe85bef049faa44f38264fa01';

@ProviderFor(feedbackSettings)
final feedbackSettingsProvider = FeedbackSettingsProvider._();

final class FeedbackSettingsProvider extends $FunctionalProvider<
    FeedbackSettingsState,
    FeedbackSettingsState,
    FeedbackSettingsState> with $Provider<FeedbackSettingsState> {
  FeedbackSettingsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'feedbackSettingsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$feedbackSettingsHash();

  @$internal
  @override
  $ProviderElement<FeedbackSettingsState> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FeedbackSettingsState create(Ref ref) {
    return feedbackSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FeedbackSettingsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FeedbackSettingsState>(value),
    );
  }
}

String _$feedbackSettingsHash() => r'9ce4f7aef180b0c19612b3818379e1dffde76f56';

@ProviderFor(localeService)
final localeServiceProvider = LocaleServiceProvider._();

final class LocaleServiceProvider
    extends $FunctionalProvider<LocaleService, LocaleService, LocaleService>
    with $Provider<LocaleService> {
  LocaleServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'localeServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$localeServiceHash();

  @$internal
  @override
  $ProviderElement<LocaleService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  LocaleService create(Ref ref) {
    return localeService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocaleService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocaleService>(value),
    );
  }
}

String _$localeServiceHash() => r'4abd27c6c098d33bebad0ba6f6444d8bcd2d12f9';

@ProviderFor(onboardingService)
final onboardingServiceProvider = OnboardingServiceProvider._();

final class OnboardingServiceProvider extends $FunctionalProvider<
    OnboardingService,
    OnboardingService,
    OnboardingService> with $Provider<OnboardingService> {
  OnboardingServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'onboardingServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$onboardingServiceHash();

  @$internal
  @override
  $ProviderElement<OnboardingService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OnboardingService create(Ref ref) {
    return onboardingService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingService>(value),
    );
  }
}

String _$onboardingServiceHash() => r'a2b43c9048e10daef793f8192109d4452a609a6f';

@ProviderFor(permissionService)
final permissionServiceProvider = PermissionServiceProvider._();

final class PermissionServiceProvider extends $FunctionalProvider<
    PermissionService,
    PermissionService,
    PermissionService> with $Provider<PermissionService> {
  PermissionServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'permissionServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$permissionServiceHash();

  @$internal
  @override
  $ProviderElement<PermissionService> $createElement(
          $ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PermissionService create(Ref ref) {
    return permissionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PermissionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PermissionService>(value),
    );
  }
}

String _$permissionServiceHash() => r'e8a4c6a70d032f30b0562531b1b884eca6fd1815';

@ProviderFor(shorebirdService)
final shorebirdServiceProvider = ShorebirdServiceProvider._();

final class ShorebirdServiceProvider extends $FunctionalProvider<
    ShorebirdService,
    ShorebirdService,
    ShorebirdService> with $Provider<ShorebirdService> {
  ShorebirdServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'shorebirdServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$shorebirdServiceHash();

  @$internal
  @override
  $ProviderElement<ShorebirdService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShorebirdService create(Ref ref) {
    return shorebirdService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShorebirdService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShorebirdService>(value),
    );
  }
}

String _$shorebirdServiceHash() => r'c3c661f72f5187249cd6d3b149796122a01fbdc6';

@ProviderFor(appUpdateService)
final appUpdateServiceProvider = AppUpdateServiceProvider._();

final class AppUpdateServiceProvider extends $FunctionalProvider<
    AppUpdateService,
    AppUpdateService,
    AppUpdateService> with $Provider<AppUpdateService> {
  AppUpdateServiceProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'appUpdateServiceProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$appUpdateServiceHash();

  @$internal
  @override
  $ProviderElement<AppUpdateService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUpdateService create(Ref ref) {
    return appUpdateService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUpdateService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUpdateService>(value),
    );
  }
}

String _$appUpdateServiceHash() => r'09995d703159df9cb2df6a283a9d9e7d19884db4';

@ProviderFor(coreServices)
final coreServicesProvider = CoreServicesProvider._();

final class CoreServicesProvider extends $FunctionalProvider<void, void, void>
    with $Provider<void> {
  CoreServicesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'coreServicesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$coreServicesHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return coreServices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$coreServicesHash() => r'e6f619bdd49e8646474af45d183084e715ee2e05';

@ProviderFor(deferredCoreServices)
final deferredCoreServicesProvider = DeferredCoreServicesProvider._();

final class DeferredCoreServicesProvider
    extends $FunctionalProvider<void, void, void> with $Provider<void> {
  DeferredCoreServicesProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'deferredCoreServicesProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$deferredCoreServicesHash();

  @$internal
  @override
  $ProviderElement<void> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  void create(Ref ref) {
    return deferredCoreServices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$deferredCoreServicesHash() =>
    r'a9758fe8a6ff6d5214b03f7144dd06a884db0435';
