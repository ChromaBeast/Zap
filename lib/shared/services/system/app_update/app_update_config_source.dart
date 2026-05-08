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
        await _remoteConfig.fetch();
        await _remoteConfig.activate();
      } catch (e) {
        AppResources.log('AppUpdate: remote config fetch failed: $e');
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

    await _remoteConfig.ensureInitialized();
    await _remoteConfig.setConfigSettings(
      RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 15),
        minimumFetchInterval:
            kDebugMode ? Duration.zero : const Duration(hours: 1),
      ),
    );
    await _remoteConfig.setDefaults(const {
      AppUpdateRemoteConfigKeys.androidMinimumVersion: '',
      AppUpdateRemoteConfigKeys.iosMinimumVersion: '',
      AppUpdateRemoteConfigKeys.androidStoreUrl: '',
      AppUpdateRemoteConfigKeys.iosStoreUrl: '',
    });
    _logExperimentSupportNoteOnce();
    _configured = true;
  }

  void _logExperimentSupportNoteOnce() {
    if (_loggedExperimentSupportNote) return;

    _loggedExperimentSupportNote = true;
    AppResources.log(
      'AppUpdate: Firebase Analytics is not bundled; Remote Config '
      'A/B experiments are intentionally unsupported. Plain app-update '
      'parameters still load normally.',
    );
  }
}
