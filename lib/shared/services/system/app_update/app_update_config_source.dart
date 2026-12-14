import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';

class FirebaseRemoteConfigAppUpdateConfigSource
    implements AppUpdateConfigSource {
  FirebaseRemoteConfigAppUpdateConfigSource({
    FirebaseRemoteConfig? remoteConfig,
    GetStorage? storage,
    Duration? cacheTtl,
  })  : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance,
        _storage = storage,
        _cacheTtl = cacheTtl ?? defaultCacheTtl;

  static const Duration defaultCacheTtl = Duration(hours: 1);
  static const String _storageKey = 'app_update.remote_config_cache';

  final FirebaseRemoteConfig _remoteConfig;
  final GetStorage? _storage;
  final Duration _cacheTtl;
  bool _configured = false;
  bool _loggedExperimentSupportNote = false;

  AppUpdateConfigSnapshot? _inMemorySnapshot;
  DateTime? _lastFetchTime;

  @override
  Future<AppUpdateConfigSnapshot> loadConfig({
    bool refreshRemote = true,
    bool forceRefresh = false,
  }) async {
    await _configureIfNeeded();

    _inMemorySnapshot ??= _readPersistentCache();

    final isCacheFresh = _inMemorySnapshot != null &&
        _lastFetchTime != null &&
        DateTime.now().difference(_lastFetchTime!) < _cacheTtl;

    if (!forceRefresh && isCacheFresh) {
      Zap.log(
        'AppUpdate: using cached remote config (age: ${DateTime.now().difference(_lastFetchTime!).inMinutes}m)',
      );
      return _inMemorySnapshot!;
    }

    // Emulator builds have no Remote Config backend: use the in-app defaults.
    if (refreshRemote && !firebaseEmulatorEnabled) {
      try {
        await _remoteConfig.fetch().timeout(
              const Duration(seconds: 4),
              onTimeout: () =>
                  throw TimeoutException('Remote Config fetch timed out'),
            );
        await _remoteConfig.activate().timeout(
              const Duration(seconds: 2),
              onTimeout: () =>
                  throw TimeoutException('Remote Config activate timed out'),
            );
        final snapshot = AppUpdateConfigSnapshot.fromMap({
          AppUpdateRemoteConfigKeys.androidMinimumVersion: _remoteConfig
              .getString(AppUpdateRemoteConfigKeys.androidMinimumVersion),
          AppUpdateRemoteConfigKeys.iosMinimumVersion: _remoteConfig
              .getString(AppUpdateRemoteConfigKeys.iosMinimumVersion),
          AppUpdateRemoteConfigKeys.androidStoreUrl: _remoteConfig
              .getString(AppUpdateRemoteConfigKeys.androidStoreUrl),
          AppUpdateRemoteConfigKeys.iosStoreUrl:
              _remoteConfig.getString(AppUpdateRemoteConfigKeys.iosStoreUrl),
        });
        _inMemorySnapshot = snapshot;
        _lastFetchTime = DateTime.now();
        _savePersistentCache(snapshot, _lastFetchTime!);
        return snapshot;
      } catch (e) {
        Zap.log('AppUpdate: remote config fetch failed: $e');
        if (_inMemorySnapshot != null) {
          return _inMemorySnapshot!;
        }
      }
    }

    if (_inMemorySnapshot != null) {
      return _inMemorySnapshot!;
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

  void _savePersistentCache(
    AppUpdateConfigSnapshot snapshot,
    DateTime fetchTime,
  ) {
    try {
      final box = _storage ?? GetStorage();
      box.write(_storageKey, {
        'timestamp': fetchTime.millisecondsSinceEpoch,
        'values': snapshot.toMap(),
      });
    } catch (e) {
      Zap.log('AppUpdate: failed to write persistent cache: $e');
    }
  }

  AppUpdateConfigSnapshot? _readPersistentCache() {
    try {
      final box = _storage ?? GetStorage();
      final raw = box.read(_storageKey);
      if (raw is! Map) return null;
      final timestamp = raw['timestamp'] as num?;
      final values = raw['values'] as Map?;
      if (timestamp != null) {
        _lastFetchTime = DateTime.fromMillisecondsSinceEpoch(timestamp.toInt());
      }
      if (values is Map) {
        return AppUpdateConfigSnapshot.fromMap(
          Map<String, Object?>.from(values),
        );
      }
    } catch (e) {
      Zap.log('AppUpdate: failed to read persistent cache: $e');
    }
    return null;
  }

  Future<void> _configureIfNeeded() async {
    if (_configured) return;

    try {
      await _remoteConfig.ensureInitialized().timeout(
            const Duration(seconds: 4),
            onTimeout: () => throw TimeoutException(
                'Remote Config initialization timed out'),
          );
      await _remoteConfig
          .setConfigSettings(
            RemoteConfigSettings(
              fetchTimeout: const Duration(seconds: 4),
              minimumFetchInterval:
                  kDebugMode ? Duration.zero : const Duration(hours: 1),
            ),
          )
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => throw TimeoutException(
                'Remote Config settings update timed out'),
          );
      await _remoteConfig.setDefaults(const {
        AppUpdateRemoteConfigKeys.androidMinimumVersion: '',
        AppUpdateRemoteConfigKeys.iosMinimumVersion: '',
        AppUpdateRemoteConfigKeys.androidStoreUrl: '',
        AppUpdateRemoteConfigKeys.iosStoreUrl: '',
      }).timeout(
        const Duration(seconds: 2),
        onTimeout: () =>
            throw TimeoutException('Remote Config defaults update timed out'),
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
