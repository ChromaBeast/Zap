import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/shared/services/system/app_update/app_update_coordinator.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/shared/services/system/app_update/app_update_service.dart';
import 'package:zap/shared/state/zap.dart';

class _Executor implements AppUpdateActionExecutor {
  final actions = <AppUpdateActionIntent>[];
  Completer<void>? pending;
  @override
  Future<void> execute(AppUpdateActionIntent intent) async {
    actions.add(intent);
    await pending?.future;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Executor executor;
  late AppUpdateService service;
  late AppUpdateCoordinator coordinator;
  var loads = 0;
  var failLoading = false;
  AppUpdateService create(
      {bool blocking = false, TargetPlatform platform = TargetPlatform.iOS}) {
    coordinator = AppUpdateCoordinator(
      platformOverride: platform,
      configSource: MapAppUpdateConfigSource({
        AppUpdateRemoteConfigKeys.androidMinimumVersion:
            blocking ? '2.0.0' : '',
        AppUpdateRemoteConfigKeys.iosMinimumVersion: blocking ? '2.0.0' : '',
        AppUpdateRemoteConfigKeys.iosStoreUrl: 'https://example.com/store',
      }),
      actionExecutor: executor,
      packageInfoLoader: () async {
        loads++;
        if (failLoading) throw StateError('Unavailable package info');
        return PackageInfo(
            appName: 'Zap',
            packageName: 'com.zap.app',
            version: '1.0.0',
            buildNumber: '1');
      },
    );
    return AppUpdateService(
        coordinator: coordinator,
        resumeRefreshDebounce: const Duration(milliseconds: 10));
  }

  setUp(() {
    Zap.testMode = true;
    executor = _Executor();
    loads = 0;
    failLoading = false;
    service = create();
  });
  tearDown(() => service.onClose());

  test('initial display disables action until checking completes', () async {
    expect(service.title, 'Checking for updates');
    expect(service.message, contains('still supported'));
    expect(service.primaryActionEnabled, isFalse);
    expect(service.currentVersionLabel, '');
    await service.refresh();
    expect(service.currentVersionLabel, '1.0.0+1');
    expect(service.hasCompletedInitialCheck.value, isTrue);
    expect(service.primaryActionEnabled, isTrue);
    expect(service.primaryActionLabel, 'Retry');
    expect(service.showGate, isFalse);
    await service.runPrimaryAction();
    expect(executor.actions, isEmpty);
  });

  test(
      'blocking iOS policy explains minimum version and opens configured store',
      () async {
    service = create(blocking: true);
    await service.refresh();
    expect(service.title, 'Update required');
    expect(service.showGate, isTrue);
    expect(service.message, contains('2.0.0'));
    expect(service.primaryActionLabel, 'Update now');
    await service.runPrimaryAction();
    expect(executor.actions.single.kind, AppUpdateActionKind.openStore);
    expect(executor.actions.single.uri.toString(), 'https://example.com/store');
    expect(service.isRunningPrimaryAction.value, isFalse);
  });

  test('a repeated Android blocking check starts immediate update only once',
      () async {
    service = create(blocking: true, platform: TargetPlatform.android);
    await service.refresh();
    await Future<void>.delayed(Duration.zero);
    await service.refresh();
    expect(executor.actions, hasLength(1));
    expect(executor.actions.single.kind,
        AppUpdateActionKind.androidImmediateUpdate);
  });

  test('pending primary action disables repeated taps and refreshes afterward',
      () async {
    service = create(blocking: true);
    await service.refresh();
    executor.pending = Completer<void>();
    final running = service.runPrimaryAction();
    expect(service.isRunningPrimaryAction.value, isTrue);
    expect(service.primaryActionEnabled, isFalse);
    await service.runPrimaryAction();
    expect(executor.actions, hasLength(1));
    executor.pending!.complete();
    await running;
    expect(service.isRunningPrimaryAction.value, isFalse);
    expect(loads, 2);
  });

  test('failed refresh can be retried without leaving loading state stuck',
      () async {
    failLoading = true;
    await service.refresh();
    expect(service.lastActionError.value, contains('Unavailable package info'));
    expect(service.hasCompletedInitialCheck.value, isTrue);
    expect(service.isChecking, isFalse);
    failLoading = false;
    await service.retry();
    expect(service.lastActionError.value, isNull);
  });

  testWidgets(
      'initial local check schedules remote refresh and debounces resume',
      (tester) async {
    service.onInit();
    for (var i = 0; i < 10 && !service.hasCompletedInitialCheck.value; i++) {
      await tester.pump();
    }
    expect(service.hasCompletedInitialCheck.value, isTrue);
    expect(loads, 1);
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 510));
    expect(loads, 2);
    service.didChangeAppLifecycleState(AppLifecycleState.paused);
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    service.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 20));
    expect(loads, 3);
  });
}
