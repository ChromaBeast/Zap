import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';

class FirebaseRemoteConfigAppUpdateConfigSource
    implements AppUpdateConfigSource {
  FirebaseRemoteConfigAppUpdateConfigSource({
    FirebaseRemoteConfig? remoteConfig,
  }) : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;
  bool _configured = false;
  bool _loggedExperimentSupportNote = false;

  @override
  Future<AppUpdateConfigSnapshot> loadConfig(
      {bool refreshRemote = true}) async {
    await _configureIfNeeded();
    if (refreshRemote) {
      try {
        await _remoteConfig.fetch().timeout(
          const Duration(seconds: 4),
          onTimeout: () => throw TimeoutException('Remote Config fetch timed out'),
        );
        await _remoteConfig.activate().timeout(
          const Duration(seconds: 2),
          onTimeout: () => throw TimeoutException('Remote Config activate timed out'),
        );
      } catch (e) {
        Zap.log('AppUpdate: remote config fetch failed: $e');
      }
    }

    return AppUpdateConfigSnapshot.fromMap({
      AppUpdateRemoteConfigKeys.androidMinimumVersion: _remoteConfig
          .getString(AppUpdateRemoteConfigKeys.androidMinimumVersion),
      AppUpdateRemoteConfigKeys.iosMinimumVersion:
          _remoteConfig.getString(AppUpdateRemoteConfigKeys.iosMinimumVersion),
      AppUpdateRemoteConfigKeys.androidStoreUrl:
          _remoteConfig.getString(AppUpdateRemoteConfigKeys.androidStoreUrl),
      AppUpdateRemoteConfigKeys.iosStoreUrl:
          _remoteConfig.getString(AppUpdateRemoteConfigKeys.iosStoreUrl),
    });
  }

  Future<void> _configureIfNeeded() async {
    if (_configured) return;

    try {
      await _remoteConfig.ensureInitialized().timeout(
        const Duration(seconds: 4),
        onTimeout: () => throw TimeoutException('Remote Config initialization timed out'),
      );
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 4),
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      ).timeout(
        const Duration(seconds: 2),
        onTimeout: () => throw TimeoutException('Remote Config settings update timed out'),
      );
      await _remoteConfig.setDefaults(const {
        AppUpdateRemoteConfigKeys.androidMinimumVersion: '',
        AppUpdateRemoteConfigKeys.iosMinimumVersion: '',
        AppUpdateRemoteConfigKeys.androidStoreUrl: '',
        AppUpdateRemoteConfigKeys.iosStoreUrl: '',
      }).timeout(
        const Duration(seconds: 2),
        onTimeout: () => throw TimeoutException('Remote Config defaults update timed out'),
      );
    } catch (e) {
      Zap.log('AppUpdate: Remote Config configuration failed/timed out: $e');
    } finally {
      _configured = true;
    }
    _logExperimentSupportNoteOnce();
  }

  void _logExperimentSupportNoteOnce() {
    if (_loggedExperimentSupportNote) return;

    _loggedExperimentSupportNote = true;
    Zap.log(
      'AppUpdate: Firebase Analytics is not bundled; Remote Config '
      'A/B experiments are intentionally unsupported. Plain app-update '
      'parameters still load normally.',
    );
  }
}
