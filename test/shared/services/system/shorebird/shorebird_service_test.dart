import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';

class _Updater extends Fake implements ShorebirdUpdater {
  @override
  bool isAvailable = true;
  UpdateStatus status = UpdateStatus.upToDate;
  Object? failure;
  Completer<void>? downloading;
  int updates = 0;
  @override
  Future<Patch?> readCurrentPatch() async => const Patch(number: 1);
  @override
  Future<Patch?> readNextPatch() async => const Patch(number: 2);
  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) async => status;
  @override
  Future<void> update({UpdateTrack? track}) async {
    updates++;
    if (failure != null) throw failure!;
    await downloading?.future;
  }
}

void main() {
  late _Updater updater;
  late ShorebirdService service;
  setUp(() {
    updater = _Updater();
    service = ShorebirdService(updater: updater);
  });

  test('status transitions update loading, version and restart prompts',
      () async {
    expect((await service.refreshStatus()).outcome,
        ShorebirdUpdateOutcome.upToDate);
    expect(service.currentPatchVersion.value, 1);
    expect(service.nextPatchVersion.value, 2);
    updater.status = UpdateStatus.outdated;
    expect((await service.refreshStatus()).outcome,
        ShorebirdUpdateOutcome.updateAvailable);
    expect(service.isUpdateAvailable.value, isTrue);
    updater.status = UpdateStatus.restartRequired;
    expect((await service.refreshStatus()).outcome,
        ShorebirdUpdateOutcome.restartRequired);
    expect(service.showRestartPrompt.value, isTrue);
    service.dismissRestartPrompt();
    expect(service.showRestartPrompt.value, isFalse);
    service.promptForRestart();
    expect(service.showRestartPrompt.value, isTrue);
    updater.status = UpdateStatus.upToDate;
    await service.refreshStatus();
    expect(service.isReadyToRestart.value, isFalse);
    expect(service.isChecking.value, isFalse);
  });

  test('download is deduplicated and installation requests a restart',
      () async {
    updater.status = UpdateStatus.outdated;
    updater.downloading = Completer<void>();
    final download = service.checkForUpdateAndInstall();
    await Future<void>.delayed(Duration.zero);
    expect(service.isDownloading.value, isTrue);
    await service.downloadUpdate();
    expect(updater.updates, 1);
    updater.downloading!.complete();
    expect((await download).outcome, ShorebirdUpdateOutcome.updateInstalled);
    expect(service.isDownloading.value, isFalse);
    expect(service.showRestartPrompt.value, isTrue);
  });

  for (final reason in UpdateFailureReason.values) {
    test('download failure ${reason.name} reports actionable state', () async {
      updater.failure = UpdateException(message: 'failed', reason: reason);
      final result = await service.downloadUpdate();
      expect(result.outcome, ShorebirdUpdateOutcome.error);
      expect(result.detail, 'failed');
      expect(service.isDownloading.value, isFalse);
      expect(service.isReadyToRestart.value, isFalse);
    });
  }

  test('unexpected download exception resets loading state', () async {
    updater.failure = StateError('failed');
    expect(
        (await service.downloadUpdate()).outcome, ShorebirdUpdateOutcome.error);
    expect(service.isDownloading.value, isFalse);
  });

  test('unavailable updater and up-to-date builds never start downloads',
      () async {
    updater.isAvailable = false;
    expect((await service.refreshStatus()).outcome,
        ShorebirdUpdateOutcome.unavailable);
    expect((await service.downloadUpdate()).outcome,
        ShorebirdUpdateOutcome.unavailable);
    updater.isAvailable = true;
    expect((await service.checkForUpdateAndInstall()).outcome,
        ShorebirdUpdateOutcome.upToDate);
    expect(updater.updates, 0);
  });
}
