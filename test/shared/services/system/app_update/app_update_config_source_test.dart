import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/services/system/app_update/app_update_config_source.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/shared/state/zap.dart';

class _FakeStorage extends Fake implements GetStorage {
  final Map<String, dynamic> data = {};

  @override
  T? read<T>(String key) => data[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async {
    data[key] = value;
  }
}

class _FakeRemoteConfig extends Fake implements FirebaseRemoteConfig {
  int fetchCalls = 0;
  bool failFetch = false;
  final Map<String, String> values = {};

  @override
  Future<void> setConfigSettings(RemoteConfigSettings settings) async {}

  @override
  Future<void> setDefaults(Map<String, dynamic> defaultParameters) async {}

  @override
  Future<void> fetch() async {
    fetchCalls++;
    if (failFetch) throw Exception('Fetch failed');
  }

  @override
  Future<bool> activate() async => true;

  @override
  String getString(String key) => values[key] ?? '';
}

void main() {
  setUp(() async {
    await Zap.reset();
    Zap.testMode = true;
  });

  tearDown(() async {
    await Zap.reset();
  });

  test('returns cached config when cache is fresh', () async {
    final storage = _FakeStorage();
    final remote = _FakeRemoteConfig();
    remote.values[AppUpdateRemoteConfigKeys.androidMinimumVersion] = '1.0.50';

    final source = FirebaseRemoteConfigAppUpdateConfigSource(
      remoteConfig: remote,
      storage: storage,
    );

    final first = await source.loadConfig();
    expect(remote.fetchCalls, 1);
    expect(first.androidMinimumVersion?.toString(), '1.0.50');

    // Second call within TTL returns cached without calling remote fetch
    final second = await source.loadConfig();
    expect(remote.fetchCalls, 1);
    expect(second.androidMinimumVersion?.toString(), '1.0.50');
  });

  test('forceRefresh bypasses fresh cache', () async {
    final storage = _FakeStorage();
    final remote = _FakeRemoteConfig();
    remote.values[AppUpdateRemoteConfigKeys.androidMinimumVersion] = '1.0.50';

    final source = FirebaseRemoteConfigAppUpdateConfigSource(
      remoteConfig: remote,
      storage: storage,
    );

    await source.loadConfig();
    expect(remote.fetchCalls, 1);

    remote.values[AppUpdateRemoteConfigKeys.androidMinimumVersion] = '1.0.55';
    final refreshed = await source.loadConfig(forceRefresh: true);
    expect(remote.fetchCalls, 2);
    expect(refreshed.androidMinimumVersion?.toString(), '1.0.55');
  });

  test('falls back to persistent cache when fetch fails', () async {
    final storage = _FakeStorage();
    final remote = _FakeRemoteConfig();
    remote.values[AppUpdateRemoteConfigKeys.androidMinimumVersion] = '1.0.42';

    final source = FirebaseRemoteConfigAppUpdateConfigSource(
      remoteConfig: remote,
      storage: storage,
    );

    // Initial successful fetch caches to storage
    await source.loadConfig();
    expect(remote.fetchCalls, 1);

    // Now fail remote fetch and force refresh
    remote.failFetch = true;
    final fallback = await source.loadConfig(forceRefresh: true);
    expect(remote.fetchCalls, 2);
    // Preserves cached version
    expect(fallback.androidMinimumVersion?.toString(), '1.0.42');
  });
}
