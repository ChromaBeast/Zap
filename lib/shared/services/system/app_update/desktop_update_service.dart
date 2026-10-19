import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'app_update_version.dart';
import 'desktop_update_client.dart';
import 'desktop_update_release.dart';

enum DesktopUpdateMode { manual, notify, automatic }

enum DesktopUpdateStatus {
  idle,
  checking,
  current,
  available,
  downloading,
  waiting,
  installing,
  failed
}

class DesktopUpdateService extends AppResource {
  DesktopUpdateService({
    required this.backend,
    required this.installedVersion,
    required DesktopUpdateMode initialMode,
    required this.saveMode,
    required this.beginInstall,
    required this.cancelInstall,
    required this.onAvailable,
    this.pollInterval = const Duration(hours: 6),
    this.idleRetryInterval = const Duration(seconds: 5),
  }) : mode = initialMode;

  final DesktopUpdateBackend backend;
  final AppVersion installedVersion;
  final Future<void> Function(DesktopUpdateMode) saveMode;
  final bool Function() beginInstall;
  final void Function() cancelInstall;
  final Future<void> Function(DesktopUpdateRelease) onAvailable;
  final Duration pollInterval;
  final Duration idleRetryInterval;
  DesktopUpdateMode mode;
  DesktopUpdateStatus status = DesktopUpdateStatus.idle;
  DesktopUpdateRelease? release;
  double progress = 0;
  String? error;
  String? _installer;
  String? _notifiedVersion;
  Timer? _poll;
  Timer? _idleRetry;
  bool _closed = false;
  bool _started = false;
  bool _automaticRequest = false;

  bool get configured => backend.configured;
  bool get busy => const [
        DesktopUpdateStatus.checking,
        DesktopUpdateStatus.downloading,
        DesktopUpdateStatus.installing
      ].contains(status);

  Future<void> start() async {
    if (_started || _closed) return;
    _started = true;
    _schedulePoll();
    if (mode != DesktopUpdateMode.manual && configured) await check();
  }

  void _emit() {
    if (!_closed) notifyListeners();
  }

  void _schedulePoll() {
    _poll?.cancel();
    if (mode == DesktopUpdateMode.manual || !configured) return;
    _poll = Timer.periodic(pollInterval, (_) => unawaited(check()));
  }

  Future<void> setMode(DesktopUpdateMode value) async {
    await saveMode(value);
    if (_closed) return;
    mode = value;
    if (_automaticRequest && value != DesktopUpdateMode.automatic) {
      _idleRetry?.cancel();
      if (status == DesktopUpdateStatus.waiting) {
        status = DesktopUpdateStatus.available;
      }
    }
    _schedulePoll();
    _emit();
  }

  Future<void> check({bool userInitiated = false}) async {
    if (busy || _closed || status == DesktopUpdateStatus.waiting) return;
    error = null;
    status = DesktopUpdateStatus.checking;
    _emit();
    try {
      final latest = await backend.check(installedVersion);
      if (_closed) return;
      if (latest?.version.toString() != release?.version.toString()) {
        _installer = null;
      }
      release = latest;
      status = latest == null
          ? DesktopUpdateStatus.current
          : DesktopUpdateStatus.available;
      _emit();
      if (latest == null) return;
      if (_notifiedVersion != latest.version.toString()) {
        _notifiedVersion = latest.version.toString();
        // Notification failures must never prevent an update.
        try {
          await onAvailable(latest);
        } catch (_) {}
      }
      if (!userInitiated && mode == DesktopUpdateMode.automatic) {
        await install(automatic: true);
      }
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> install({bool automatic = false}) async {
    final latest = release;
    if (latest == null || busy || _closed) return;
    _idleRetry?.cancel();
    _automaticRequest = automatic;
    error = null;
    status = DesktopUpdateStatus.downloading;
    _emit();
    try {
      _installer ??= await backend.download(latest, (value) {
        progress = value;
        _emit();
      });
      if (_closed) return;
      if (automatic && mode != DesktopUpdateMode.automatic) {
        status = DesktopUpdateStatus.available;
        _emit();
        return;
      }
      await _installWhenIdle();
    } catch (e) {
      _fail(e);
    }
  }

  Future<void> _installWhenIdle() async {
    if (_closed) return;
    if (!beginInstall()) {
      status = DesktopUpdateStatus.waiting;
      _emit();
      _idleRetry = Timer(idleRetryInterval, () => unawaited(_retryInstall()));
      return;
    }
    status = DesktopUpdateStatus.installing;
    _emit();
    try {
      await backend.install(_installer!);
    } catch (_) {
      cancelInstall();
      rethrow;
    }
  }

  Future<void> _retryInstall() async {
    try {
      await _installWhenIdle();
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object failure) {
    if (_closed) return;
    _installer = null;
    Zap.log('Desktop update failed: $failure');
    error = failure.toString();
    status = DesktopUpdateStatus.failed;
    _emit();
  }

  void cancelPendingInstall() {
    if (status != DesktopUpdateStatus.waiting) return;
    _idleRetry?.cancel();
    status = DesktopUpdateStatus.available;
    _emit();
  }

  @override
  void onClose() {
    _closed = true;
    _poll?.cancel();
    _idleRetry?.cancel();
    super.onClose();
  }
}
