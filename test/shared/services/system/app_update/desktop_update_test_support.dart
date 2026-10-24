import 'package:zap/shared/services/system/app_update/app_update_version.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_client.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_release.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';

DesktopUpdateRelease updateRelease() => DesktopUpdateRelease(
      version: AppVersion.parse('1.1.0+2'),
      url: Uri.parse(
          'https://github.com/ChromaBeast/Zap-releases/releases/download/v1.1.0/Zap-Setup.exe'),
      sha256: '0' * 64,
      size: 3,
      notes: 'Faster transfers and improved reliability.',
    );

class FakeDesktopUpdateBackend implements DesktopUpdateBackend {
  @override
  bool configured = true;
  DesktopUpdateRelease? latest = updateRelease();
  int checks = 0, downloads = 0, installs = 0;
  Future<DesktopUpdateRelease?> Function()? checkOverride;
  Future<String> Function()? downloadOverride;
  bool failInstall = false;
  @override
  Future<DesktopUpdateRelease?> check(AppVersion installed) async {
    checks++;
    return checkOverride == null ? latest : await checkOverride!();
  }

  @override
  Future<String> download(
      DesktopUpdateRelease release, void Function(double) onProgress) async {
    downloads++;
    onProgress(1);
    return downloadOverride == null
        ? 'verified.exe'
        : await downloadOverride!();
  }

  @override
  Future<void> install(String path) async {
    installs++;
    if (failInstall) throw StateError('Could not launch installer');
  }
}

DesktopUpdateService updateService(
  FakeDesktopUpdateBackend backend, {
  DesktopUpdateMode mode = DesktopUpdateMode.notify,
  bool Function()? beginInstall,
  void Function()? cancelInstall,
  Future<void> Function(DesktopUpdateMode)? saveMode,
  Future<void> Function(DesktopUpdateRelease)? onAvailable,
}) =>
    DesktopUpdateService(
      backend: backend,
      installedVersion: AppVersion.parse('1.0.0+1'),
      initialMode: mode,
      saveMode: saveMode ?? (_) async {},
      beginInstall: beginInstall ?? () => true,
      cancelInstall: cancelInstall ?? () {},
      onAvailable: onAvailable ?? (_) async {},
    );
