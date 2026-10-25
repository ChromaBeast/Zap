import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';

enum AppUpdatePlatformTarget {
  android,
  ios,
  other,
}

enum AppUpdateRequirement {
  none,
  patchAvailable,
  restartRequired,
  blockingUpdateRequired,
}

enum AppUpdateActionKind {
  none,
  downloadShorebirdPatch,
  restartApp,
  androidImmediateUpdate,
  openStore,
}

class AppUpdateActionIntent {
  const AppUpdateActionIntent({
    required this.kind,
    required this.platform,
    this.uri,
    this.reason,
  });

  final AppUpdateActionKind kind;
  final AppUpdatePlatformTarget platform;
  final Uri? uri;
  final String? reason;

  bool get isNoop => kind == AppUpdateActionKind.none;
}

abstract interface class AppUpdateActionExecutor {
  Future<void> execute(AppUpdateActionIntent intent);
}

class AppUpdateAppInfo {
  const AppUpdateAppInfo({
    required this.packageName,
    required this.versionName,
    required this.buildNumber,
    required this.version,
  });

  final String packageName;
  final String versionName;
  final String buildNumber;
  final AppVersion version;
}

class AppUpdateConfigSnapshot {
  const AppUpdateConfigSnapshot({
    this.androidMinimumVersion,
    this.iosMinimumVersion,
    this.androidStoreUrl,
    this.iosStoreUrl,
  });

  final AppVersion? androidMinimumVersion;
  final AppVersion? iosMinimumVersion;
  final Uri? androidStoreUrl;
  final Uri? iosStoreUrl;

  AppVersion? minimumVersionFor(AppUpdatePlatformTarget platform) {
    return switch (platform) {
      AppUpdatePlatformTarget.android => androidMinimumVersion,
      AppUpdatePlatformTarget.ios => iosMinimumVersion,
      AppUpdatePlatformTarget.other => null,
    };
  }

  Uri? storeUriFor(AppUpdatePlatformTarget platform) {
    return switch (platform) {
      AppUpdatePlatformTarget.android => androidStoreUrl,
      AppUpdatePlatformTarget.ios => iosStoreUrl,
      AppUpdatePlatformTarget.other => null,
    };
  }

  factory AppUpdateConfigSnapshot.fromMap(Map<String, Object?> values) {
    final androidMinValue =
        values[AppUpdateRemoteConfigKeys.androidMinimumVersion];
    final iosMinValue = values[AppUpdateRemoteConfigKeys.iosMinimumVersion];
    final androidStoreValue = values[AppUpdateRemoteConfigKeys.androidStoreUrl];
    final iosStoreValue = values[AppUpdateRemoteConfigKeys.iosStoreUrl];

    return AppUpdateConfigSnapshot(
      androidMinimumVersion: _parseVersion(androidMinValue),
      iosMinimumVersion: _parseVersion(iosMinValue),
      androidStoreUrl: _parseUri(androidStoreValue),
      iosStoreUrl: _parseUri(iosStoreValue),
    );
  }

  Map<String, String> toMap() {
    return {
      AppUpdateRemoteConfigKeys.androidMinimumVersion:
          androidMinimumVersion?.toString() ?? '',
      AppUpdateRemoteConfigKeys.iosMinimumVersion:
          iosMinimumVersion?.toString() ?? '',
      AppUpdateRemoteConfigKeys.androidStoreUrl:
          androidStoreUrl?.toString() ?? '',
      AppUpdateRemoteConfigKeys.iosStoreUrl:
          iosStoreUrl?.toString() ?? '',
    };
  }

  static AppVersion? _parseVersion(Object? value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return null;
    return AppVersion.parse(raw);
  }

  static Uri? _parseUri(Object? value) {
    final raw = value?.toString().trim() ?? '';
    if (raw.isEmpty) return null;
    return Uri.tryParse(raw);
  }
}

abstract interface class AppUpdateConfigSource {
  Future<AppUpdateConfigSnapshot> loadConfig({
    bool refreshRemote = true,
    bool forceRefresh = false,
  });
}

class MapAppUpdateConfigSource implements AppUpdateConfigSource {
  const MapAppUpdateConfigSource(this.values);

  final Map<String, Object?> values;

  @override
  Future<AppUpdateConfigSnapshot> loadConfig({
    bool refreshRemote = true,
    bool forceRefresh = false,
  }) async {
    return AppUpdateConfigSnapshot.fromMap(values);
  }
}

class AppUpdateEvaluation {
  const AppUpdateEvaluation({
    required this.platform,
    required this.installedApp,
    required this.requirement,
    required this.message,
    this.config,
    this.shorebirdResult,
    this.minimumSupportedVersion,
    this.storeUri,
    this.actionIntent,
  });

  final AppUpdatePlatformTarget platform;
  final AppUpdateAppInfo installedApp;
  final AppUpdateRequirement requirement;
  final String message;
  final AppUpdateConfigSnapshot? config;
  final ShorebirdUpdateResult? shorebirdResult;
  final AppVersion? minimumSupportedVersion;
  final Uri? storeUri;
  final AppUpdateActionIntent? actionIntent;

  bool get isBlockingUpdateRequired =>
      requirement == AppUpdateRequirement.blockingUpdateRequired;

  bool get isPatchAvailable =>
      requirement == AppUpdateRequirement.patchAvailable;

  bool get isRestartRequired =>
      requirement == AppUpdateRequirement.restartRequired;

  bool get hasAction => actionIntent != null && !actionIntent!.isNoop;
}

class AppUpdateRemoteConfigKeys {
  static const androidMinimumVersion = 'app_update_android_min_version';
  static const iosMinimumVersion = 'app_update_ios_min_version';
  static const androidStoreUrl = 'app_update_android_store_url';
  static const iosStoreUrl = 'app_update_ios_store_url';
}
