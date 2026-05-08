import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zap/shared/services/system/app_update/app_update_coordinator.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';

class _FakeExecutor implements AppUpdateActionExecutor {
  final executed = <AppUpdateActionIntent>[];

  @override
  Future<void> execute(AppUpdateActionIntent intent) async {
    executed.add(intent);
  }
}

Future<PackageInfo> _packageInfo({
  required String version,
  required String buildNumber,
  String packageName = 'com.example.unishare',
}) async {
  return PackageInfo(
    appName: 'AppResources',
    packageName: packageName,
    version: version,
    buildNumber: buildNumber,
    buildSignature: '',
    installerStore: '',
  );
}

void main() {
  test('blocking policy requires store update below minimum supported version',
      () {
    final coordinator = AppUpdateCoordinator(
      platformOverride: TargetPlatform.android,
    );
    final evaluation = coordinator.evaluate(
      appInfo: AppUpdateAppInfo(
        packageName: 'com.example.unishare',
        versionName: '1.0.0',
        buildNumber: '10',
        version: AppVersion.parse('1.0.0+10'),
      ),
      config: AppUpdateConfigSnapshot.fromMap(const {
        AppUpdateRemoteConfigKeys.androidMinimumVersion: '1.2.0+0',
        AppUpdateRemoteConfigKeys.androidStoreUrl:
            'https://play.google.com/store/apps/details?id=com.example.unishare',
      }),
    );

    expect(evaluation.isBlockingUpdateRequired, isTrue);
    expect(evaluation.minimumSupportedVersion.toString(), '1.2.0+0');
    expect(evaluation.actionIntent?.kind,
        AppUpdateActionKind.androidImmediateUpdate);
  });

  test('shorebird patch availability is exposed as a non-blocking update', () {
    final coordinator = AppUpdateCoordinator(
      platformOverride: TargetPlatform.iOS,
    );
    final evaluation = coordinator.evaluate(
      appInfo: AppUpdateAppInfo(
        packageName: 'com.example.unishare',
        versionName: '1.0.0',
        buildNumber: '10',
        version: AppVersion.parse('1.0.0+10'),
      ),
      config: const AppUpdateConfigSnapshot(),
      shorebirdResult: ShorebirdUpdateResult.updateAvailable(),
    );

    expect(evaluation.isPatchAvailable, isTrue);
    expect(evaluation.isBlockingUpdateRequired, isFalse);
    expect(evaluation.actionIntent?.kind,
        AppUpdateActionKind.downloadShorebirdPatch);
  });

  test('refresh loads app info config and syncs executor-friendly state', () async {
    final executor = _FakeExecutor();
    final coordinator = AppUpdateCoordinator(
      platformOverride: TargetPlatform.android,
      configSource: const MapAppUpdateConfigSource({
        AppUpdateRemoteConfigKeys.androidMinimumVersion: '2.0.0+0',
        AppUpdateRemoteConfigKeys.androidStoreUrl: 'https://example.com/store',
      }),
      packageInfoLoader: () => _packageInfo(version: '1.0.0', buildNumber: '1'),
      actionExecutor: executor,
    );

    final evaluation = await coordinator.refresh(refreshShorebird: false);

    expect(coordinator.currentAppInfo.value?.version.toString(), '1.0.0+1');
    expect(coordinator.currentConfig.value?.androidStoreUrl.toString(),
        'https://example.com/store');
    expect(evaluation.isBlockingUpdateRequired, isTrue);
    expect(coordinator.isBlockingUpdateRequired.value, isTrue);
    expect(evaluation.actionIntent?.kind,
        AppUpdateActionKind.androidImmediateUpdate);

    await coordinator.runAction(evaluation.actionIntent!);
    expect(executor.executed, hasLength(1));
    expect(executor.executed.single.kind,
        AppUpdateActionKind.androidImmediateUpdate);
  });
}
