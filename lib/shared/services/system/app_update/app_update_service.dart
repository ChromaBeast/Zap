import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/services/system/app_update/app_update_coordinator.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

class AppUpdateService extends AppResource with WidgetsBindingObserver {
  AppUpdateService({
    required AppUpdateCoordinator coordinator,
    Duration resumeRefreshDebounce = const Duration(seconds: 2),
  })  : _coordinator = coordinator,
        _resumeRefreshDebounce = resumeRefreshDebounce;

  static AppUpdateService get to => Zap.find<AppUpdateService>();

  final AppUpdateCoordinator _coordinator;
  final Duration _resumeRefreshDebounce;

  final hasCompletedInitialCheck = false.signal;
  final isRunningPrimaryAction = false.signal;
  final lastActionError = nullableAppSignalString();

  Timer? _resumeRefreshTimer;
  String? _autoTriggeredVersionKey;
  bool _hasScheduledBackgroundRefresh = false;

  bool get isChecking => _coordinator.isChecking.value;
  bool get isBlockingUpdateRequired =>
      _coordinator.isBlockingUpdateRequired.value;
  bool get isPatchAvailable => _coordinator.isPatchAvailable.value;
  bool get isRestartRequired => _coordinator.isRestartRequired.value;
  AppUpdateEvaluation? get evaluation => _coordinator.currentEvaluation.value;
  AppUpdateAppInfo? get currentAppInfo => _coordinator.currentAppInfo.value;

  String get currentVersionLabel {
    final info = currentAppInfo;
    if (info == null) return '';
    return '${info.versionName}+${info.buildNumber}';
  }

  String get title {
    if (!hasCompletedInitialCheck.value) return AppCopy.text('ui27b05f68');
    if (isBlockingUpdateRequired) return AppCopy.text('ui825b7695');
    if (isRestartRequired) return AppCopy.text('uibbbbda26');
    if (isPatchAvailable) return AppCopy.text('ui676409df');
    return AppCopy.text('ui27b05f68');
  }

  String get message {
    if (!hasCompletedInitialCheck.value) {
      return 'Please wait while Zap checks whether this version is still supported.';
    }
    final current = currentVersionLabel;
    final minVersion = evaluation?.minimumSupportedVersion?.toString();
    if (isBlockingUpdateRequired) {
      if (minVersion != null && minVersion.isNotEmpty) {
        final prefix = current.isEmpty ? 'This version' : 'Version $current';
        return '$prefix is no longer supported. Update to at least $minVersion to continue using Zap.';
      }
      return 'This version of Zap is no longer supported. Update to continue.';
    }
    return evaluation?.message ?? 'Please wait while Zap checks for updates.';
  }

  String get primaryActionLabel {
    if (isRunningPrimaryAction.value) return 'Starting update…';
    if (!hasCompletedInitialCheck.value) return 'Checking…';

    return switch (evaluation?.actionIntent?.kind) {
      AppUpdateActionKind.androidImmediateUpdate => 'Update now',
      AppUpdateActionKind.openStore => 'Update now',
      AppUpdateActionKind.restartApp => 'Restart app',
      AppUpdateActionKind.downloadShorebirdPatch => 'Download update',
      _ when !hasCompletedInitialCheck.value && isChecking => 'Checking…',
      _ => 'Retry',
    };
  }

  bool get showGate => isBlockingUpdateRequired;

  bool get primaryActionEnabled =>
      !isRunningPrimaryAction.value &&
      (isBlockingUpdateRequired || hasCompletedInitialCheck.value);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_runInitialCheck());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _resumeRefreshTimer?.cancel();
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;

    _resumeRefreshTimer?.cancel();
    _resumeRefreshTimer = Timer(_resumeRefreshDebounce, () {
      unawaited(refresh(forceRefresh: false));
    });
  }

  Future<void> refresh({bool forceRefresh = false}) async {
    try {
      await _coordinator.refresh(forceRefresh: forceRefresh);
      hasCompletedInitialCheck.value = true;
      lastActionError.value = null;
      if (isBlockingUpdateRequired) {
        unawaited(_maybeAutoTriggerImmediateUpdate());
      }
    } catch (e) {
      hasCompletedInitialCheck.value = true;
      lastActionError.value = e.toString();
      Zap.log('AppUpdate: refresh failed: $e');
    }
  }

  Future<void> checkNow() => refresh(forceRefresh: true);

  Future<void> _runInitialCheck() async {
    try {
      await _coordinator.refresh(refreshRemoteConfig: false);
      hasCompletedInitialCheck.value = true;
      lastActionError.value = null;
      if (isBlockingUpdateRequired) {
        unawaited(_maybeAutoTriggerImmediateUpdate());
      } else {
        _scheduleBackgroundRefresh();
      }
    } catch (e) {
      hasCompletedInitialCheck.value = true;
      lastActionError.value = e.toString();
      Zap.log('AppUpdate: initial check failed: $e');
      _scheduleBackgroundRefresh();
    }
  }

  void _scheduleBackgroundRefresh() {
    if (_hasScheduledBackgroundRefresh) return;
    _hasScheduledBackgroundRefresh = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        unawaited(refresh());
      });
    });
  }

  Future<void> retry() => refresh();

  Future<void> runPrimaryAction() async {
    final intent = evaluation?.actionIntent;
    if (intent == null || intent.isNoop || isRunningPrimaryAction.value) {
      return;
    }

    isRunningPrimaryAction.value = true;
    lastActionError.value = null;
    try {
      await _coordinator.runAction(intent);
    } catch (e) {
      lastActionError.value = e.toString();
      AppToast.error(AppCopy.text('ui889579c'),
          detail: ErrorFeedbackMapper.toastDetail(e));
    } finally {
      isRunningPrimaryAction.value = false;
      await refresh();
    }
  }

  Future<void> _maybeAutoTriggerImmediateUpdate() async {
    final intent = evaluation?.actionIntent;
    if (intent == null ||
        intent.kind != AppUpdateActionKind.androidImmediateUpdate ||
        isRunningPrimaryAction.value) {
      return;
    }

    final currentKey = '$currentVersionLabel:${intent.kind.name}';
    if (_autoTriggeredVersionKey == currentKey) {
      return;
    }
    _autoTriggeredVersionKey = currentKey;
    await runPrimaryAction();
  }
}
