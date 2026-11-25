// Hooks the generated test bundle (scripts/generate_test_bundle.dart) runs
// around every bundled file. Each test file used to get a fresh isolate;
// these put back the process-wide state one file can leave for the next.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/state/zap.dart';

import '../shared/get_storage_test_support.dart';

HttpOverrides? _httpOverrides;
PathProviderPlatform? _pathProvider;

/// Runs once per bundle shard before any file's tests are declared.
void prepareTestBundle() {
  // Most files initialise the binding anyway; doing it up front means every
  // file sees the same binding (and its stubbed HttpClient) regardless of
  // which file happened to run first.
  TestWidgetsFlutterBinding.ensureInitialized();
  _httpOverrides = HttpOverrides.current;
  setUpAll(() async {
    // GetStorage caches each container forever. If a widget test were the
    // first to touch the default box, its load would belong to that test's
    // fake-async zone and never finish for later files, so open it here in
    // a real zone (backed by a temp directory) before any file runs.
    await initTestStorage('test_bundle');
    await GetStorage.init();
    _pathProvider = PathProviderPlatform.instance;
  });
}

/// Registers restore hooks for the file whose `main()` is declared next.
/// Registered before the file's own hooks, so they run after its
/// `tearDownAll` callbacks.
void isolateBundledFile() {
  tearDownAll(() async {
    final binding = TestWidgetsFlutterBinding.instance;
    // The binding never resets these between tests; a fresh isolate did.
    for (final view in binding.platformDispatcher.views) {
      view.reset();
    }
    binding.platformDispatcher.clearAllTestValues();
    debugDefaultTargetPlatformOverride = null;
    HttpOverrides.global = _httpOverrides;
    if (_pathProvider != null) PathProviderPlatform.instance = _pathProvider!;
    AppCopy.language = 'en';
    ForegroundServiceManager.resetForTesting();
    await Zap.reset();
    await GetStorage().erase();
  });
}
