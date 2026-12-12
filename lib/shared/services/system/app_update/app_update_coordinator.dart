import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:zap/shared/state/zap.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';

class AppUpdateCoordinator extends AppResource {
  AppUpdateCoordinator({
    AppUpdateConfigSource? configSource,
    Future<PackageInfo> Function()? packageInfoLoader,
    ShorebirdService? shorebirdService,
    AppUpdateActionExecutor? actionExecutor,
    TargetPlatform? platformOverride,
  })  : _configSource = configSource,
        _packageInfoLoader = packageInfoLoader ?? PackageInfo.fromPlatform,
        _shorebirdService = shorebirdService,
        _actionExecutor = actionExecutor,
        _platformOverride = platformOverride;

  final AppUpdateConfigSource? _configSource;
  final Future<PackageInfo> Function() _packageInfoLoader;
  final ShorebirdService? _shorebirdService;
  final AppUpdateActionExecutor? _actionExecutor;
  final TargetPlatform? _platformOverride;

  final isChecking = false.signal;
  final isBlockingUpdateRequired = false.signal;
  final isPatchAvailable = false.signal;
  final isRestartRequired = false.signal;
  final currentAppInfo = NullableAppSignal<AppUpdateAppInfo>();
  final currentConfig = NullableAppSignal<AppUpdateConfigSnapshot>();
  final currentEvaluation = NullableAppSignal<AppUpdateEvaluation>();
  final lastShorebirdResult = NullableAppSignal<ShorebirdUpdateResult>();

  AppUpdatePlatformTarget get platformTarget {
    final platform = _platformOverride ?? defaultTargetPlatform;
    return switch (platform) {
      TargetPlatform.android => AppUpdatePlatformTarget.android,
      TargetPlatform.iOS => AppUpdatePlatformTarget.ios,
      _ => AppUpdatePlatformTarget.other,
    };
  }

  Future<AppUpdateAppInfo> loadAppInfo() async {
    final info = await _packageInfoLoader();
    final version = AppVersion.parse('${info.version}+${info.buildNumber}');
    final appInfo = AppUpdateAppInfo(
      packageName: info.packageName,
      versionName: info.version,
      buildNumber: info.buildNumber,
      version: version,
    );
    currentAppInfo.value = appInfo;
    return appInfo;
  }

  Future<AppUpdateConfigSnapshot> loadConfig({
    bool refreshRemote = true,
    bool forceRefresh = false,
  }) async {
    final source = _configSource;
    if (source == null) {
      final empty = const AppUpdateConfigSnapshot();
      currentConfig.value = empty;
      return empty;
    }
    final config = await source.loadConfig(
      refreshRemote: refreshRemote,
      forceRefresh: forceRefresh,
    );
    return currentConfig.value = config;
  }

  Future<ShorebirdUpdateResult?> refreshShorebirdStatus({
    bool showLoadingState = false,
  }) async {
    final service = _shorebirdService;
    if (service == null) return null;
    try {
      final result = await service
          .refreshStatus(showLoadingState: showLoadingState)
          .timeout(
            const Duration(seconds: 4),
            onTimeout: () =>
                throw TimeoutException('Shorebird status check timed out'),
          );
      lastShorebirdResult.value = result;
      return result;
    } catch (e) {
      Zap.log('AppUpdate: shorebird status check failed/timed out: $e');
      return ShorebirdUpdateResult.unavailable();
    }
  }

  Future<AppUpdateEvaluation> refresh({
    bool refreshShorebird = true,
    bool refreshRemoteConfig = true,
    bool forceRefresh = false,
  }) async {
    if (isChecking.value) {
      return currentEvaluation.value ?? _fallbackEvaluation();
    }

    isChecking.value = true;
    try {
      final appInfo = await loadAppInfo();
      final config = await loadConfig(
        refreshRemote: refreshRemoteConfig,
        forceRefresh: forceRefresh,
      );
      final shorebird = refreshShorebird
          ? await refreshShorebirdStatus(showLoadingState: false)
          : lastShorebirdResult.value;
      final evaluation = evaluate(
        appInfo: appInfo,
        config: config,
        shorebirdResult: shorebird,
      );
      currentEvaluation.value = evaluation;
      _syncFlags(evaluation);
      return evaluation;
    } finally {
      isChecking.value = false;
    }
  }

  AppUpdateEvaluation evaluate({
    required AppUpdateAppInfo appInfo,
    required AppUpdateConfigSnapshot config,
    ShorebirdUpdateResult? shorebirdResult,
  }) {
    final platform = platformTarget;
    final minVersion = config.minimumVersionFor(platform);
    final storeUri = config.storeUriFor(platform) ??
        _defaultStoreUriFor(platform, packageName: appInfo.packageName);
    final installed = appInfo.version;

    if (minVersion != null && installed.isOlderThan(minVersion)) {
      return _buildEvaluation(
        platform: platform,
        appInfo: appInfo,
        config: config,
        requirement: AppUpdateRequirement.blockingUpdateRequired,
        message: AppCopy.text('ui59ec076'),
        minimumSupportedVersion: minVersion,
        storeUri: storeUri,
        actionIntent: _blockingIntent(platform, storeUri),
        shorebirdResult: shorebirdResult,
      );
    }

    if (shorebirdResult != null) {
      if (shorebirdResult.outcome == ShorebirdUpdateOutcome.restartRequired) {
        return _buildEvaluation(
          platform: platform,
          appInfo: appInfo,
          config: config,
          requirement: AppUpdateRequirement.restartRequired,
          message: shorebirdResult.message,
          storeUri: storeUri,
          actionIntent: const AppUpdateActionIntent(
            kind: AppUpdateActionKind.restartApp,
            platform: AppUpdatePlatformTarget.other,
          ),
          shorebirdResult: shorebirdResult,
        );
      }

      if (shorebirdResult.outcome == ShorebirdUpdateOutcome.updateAvailable) {
        return _buildEvaluation(
          platform: platform,
          appInfo: appInfo,
          config: config,
          requirement: AppUpdateRequirement.patchAvailable,
          message: shorebirdResult.message,
          storeUri: storeUri,
          actionIntent: const AppUpdateActionIntent(
            kind: AppUpdateActionKind.downloadShorebirdPatch,
            platform: AppUpdatePlatformTarget.other,
          ),
          shorebirdResult: shorebirdResult,
        );
      }
    }

    return _buildEvaluation(
      platform: platform,
      appInfo: appInfo,
      config: config,
      requirement: AppUpdateRequirement.none,
      message: AppCopy.text('ui5edca568'),
      storeUri: storeUri,
      shorebirdResult: shorebirdResult,
    );
  }

  Uri? _defaultStoreUriFor(
    AppUpdatePlatformTarget platform, {
    required String packageName,
  }) {
    if (platform != AppUpdatePlatformTarget.android || packageName.isEmpty) {
      return null;
    }
    return Uri.https(
      'play.google.com',
      '/store/apps/details',
      {'id': packageName},
    );
  }

  Future<void> runAction(AppUpdateActionIntent intent) async {
    final executor = _actionExecutor;
    if (executor == null || intent.isNoop) return;
    await executor.execute(intent);
  }

  AppUpdateEvaluation _buildEvaluation({
    required AppUpdatePlatformTarget platform,
    required AppUpdateAppInfo appInfo,
    required AppUpdateConfigSnapshot config,
    required AppUpdateRequirement requirement,
    required String message,
    required Uri? storeUri,
    required ShorebirdUpdateResult? shorebirdResult,
    AppVersion? minimumSupportedVersion,
    AppUpdateActionIntent? actionIntent,
  }) {
    return AppUpdateEvaluation(
      platform: platform,
      installedApp: appInfo,
      requirement: requirement,
      message: message,
      config: config,
      shorebirdResult: shorebirdResult,
      minimumSupportedVersion: minimumSupportedVersion,
      storeUri: storeUri,
      actionIntent: actionIntent,
    );
  }

  AppUpdateActionIntent? _blockingIntent(
    AppUpdatePlatformTarget platform,
    Uri? storeUri,
  ) {
    if (platform == AppUpdatePlatformTarget.android) {
      return AppUpdateActionIntent(
        kind: AppUpdateActionKind.androidImmediateUpdate,
        platform: platform,
        uri: storeUri,
        reason: 'minimum_supported_version',
      );
    }

    if (storeUri != null) {
      return AppUpdateActionIntent(
        kind: AppUpdateActionKind.openStore,
        platform: platform,
        uri: storeUri,
        reason: 'minimum_supported_version',
      );
    }

    return const AppUpdateActionIntent(
      kind: AppUpdateActionKind.none,
      platform: AppUpdatePlatformTarget.other,
      reason: 'no_store_url_available',
    );
  }

  void _syncFlags(AppUpdateEvaluation evaluation) {
    isBlockingUpdateRequired.value = evaluation.isBlockingUpdateRequired;
    isPatchAvailable.value = evaluation.isPatchAvailable;
    isRestartRequired.value = evaluation.isRestartRequired;
  }

  AppUpdateEvaluation _fallbackEvaluation() {
    final appInfo = currentAppInfo.value ??
        AppUpdateAppInfo(
          packageName: '',
          versionName: '0.0.0',
          buildNumber: '0',
          version: const AppVersion(major: 0, minor: 0, patch: 0),
        );
    return AppUpdateEvaluation(
      platform: platformTarget,
      installedApp: appInfo,
      requirement: AppUpdateRequirement.none,
      message: AppCopy.text('ui40c424d6'),
      config: currentConfig.value,
      shorebirdResult: lastShorebirdResult.value,
    );
  }
}
