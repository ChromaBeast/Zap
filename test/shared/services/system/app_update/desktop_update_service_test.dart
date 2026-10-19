import 'dart:async';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_release.dart';
import 'package:zap/shared/services/system/app_update/desktop_update_service.dart';
import 'desktop_update_test_support.dart';

void main() {
  test('manual mode makes no startup or scheduled requests', () {
    fakeAsync((clock) {
      final backend = FakeDesktopUpdateBackend();
      final service = updateService(backend, mode: DesktopUpdateMode.manual);
      service.start();
      clock.flushMicrotasks();
      clock.elapse(const Duration(days: 1));
      expect(backend.checks, 0);
      service.onClose();
    });
  });
  test('notify mode checks at startup and periodically, notifying once', () {
    fakeAsync((clock) {
      final backend = FakeDesktopUpdateBackend();
      var notices = 0;
      final service = updateService(backend, onAvailable: (_) async {
        notices++;
      });
      service.start();
      clock.flushMicrotasks();
      expect(service.status, DesktopUpdateStatus.available);
      clock.elapse(const Duration(hours: 6));
      clock.flushMicrotasks();
      expect(backend.checks, 2);
      expect(notices, 1);
      expect(backend.downloads, 0);
      service.onClose();
    });
  });
  test('automatic startup downloads and installs', () async {
    final backend = FakeDesktopUpdateBackend();
    final service = updateService(backend, mode: DesktopUpdateMode.automatic);
    await service.start();
    expect(backend.installs, 1);
    expect(service.status, DesktopUpdateStatus.installing);
    service.onClose();
  });
  test('manual check does not unexpectedly install in automatic mode',
      () async {
    final backend = FakeDesktopUpdateBackend();
    final service = updateService(backend, mode: DesktopUpdateMode.automatic);
    await service.check(userInitiated: true);
    expect(backend.downloads, 0);
    await service.install();
    expect(backend.installs, 1);
    service.onClose();
  });
  test('installation waits for transfers and starts when idle', () {
    fakeAsync((clock) {
      final backend = FakeDesktopUpdateBackend();
      var idle = false;
      final service = updateService(backend,
          mode: DesktopUpdateMode.automatic, beginInstall: () => idle);
      service.start();
      clock.flushMicrotasks();
      expect(service.status, DesktopUpdateStatus.waiting);
      expect(backend.installs, 0);
      idle = true;
      clock.elapse(const Duration(seconds: 5));
      clock.flushMicrotasks();
      expect(backend.installs, 1);
      service.onClose();
    });
  });
  test('manual preference cancels automatic pending installation', () {
    fakeAsync((clock) {
      final backend = FakeDesktopUpdateBackend();
      var idle = false;
      final service = updateService(backend,
          mode: DesktopUpdateMode.automatic, beginInstall: () => idle);
      service.start();
      clock.flushMicrotasks();
      service.setMode(DesktopUpdateMode.manual);
      clock.flushMicrotasks();
      idle = true;
      clock.elapse(const Duration(days: 1));
      expect(service.status, DesktopUpdateStatus.available);
      expect(backend.installs, 0);
      expect(backend.checks, 1);
      service.onClose();
    });
  });
  test('policy change during download cancels automatic handoff', () async {
    final downloaded = Completer<String>();
    final backend = FakeDesktopUpdateBackend()
      ..downloadOverride = () => downloaded.future;
    final service = updateService(backend, mode: DesktopUpdateMode.automatic);
    final started = service.start();
    await Future<void>.delayed(Duration.zero);
    expect(service.status, DesktopUpdateStatus.downloading);
    await service.setMode(DesktopUpdateMode.manual);
    downloaded.complete('verified.exe');
    await started;
    expect(backend.installs, 0);
    expect(service.status, DesktopUpdateStatus.available);
    service.onClose();
  });
  test('user can cancel a pending manual installation', () async {
    final backend = FakeDesktopUpdateBackend();
    final service = updateService(backend, beginInstall: () => false);
    await service.check(userInitiated: true);
    await service.install();
    service.cancelPendingInstall();
    expect(service.status, DesktopUpdateStatus.available);
    expect(backend.installs, 0);
    service.onClose();
  });
  test('failed handoff releases the transfer reservation', () async {
    final backend = FakeDesktopUpdateBackend()..failInstall = true;
    var released = false;
    final service = updateService(backend, cancelInstall: () {
      released = true;
    });
    await service.check(userInitiated: true);
    await service.install();
    expect(released, isTrue);
    expect(service.status, DesktopUpdateStatus.failed);
    service.onClose();
  });
  test('rejected feed never downloads or installs', () async {
    final backend = FakeDesktopUpdateBackend()
      ..checkOverride =
          () async => throw const FormatException('Bad signature');
    final service = updateService(backend, mode: DesktopUpdateMode.automatic);
    await service.start();
    expect(service.status, DesktopUpdateStatus.failed);
    expect(backend.downloads, 0);
    expect(backend.installs, 0);
    service.onClose();
  });
  test('no newer version reports up to date', () async {
    final backend = FakeDesktopUpdateBackend()..latest = null;
    final service = updateService(backend);
    await service.start();
    expect(service.status, DesktopUpdateStatus.current);
    expect(backend.installs, 0);
    service.onClose();
  });
  test('failed persistence preserves the previous policy', () async {
    final service = updateService(FakeDesktopUpdateBackend(),
        saveMode: (_) async => throw StateError('Disk full'));
    await expectLater(
        service.setMode(DesktopUpdateMode.automatic), throwsStateError);
    expect(service.mode, DesktopUpdateMode.notify);
    service.onClose();
  });
  test('concurrent checks share the active operation', () async {
    final backend = FakeDesktopUpdateBackend();
    final completion = Completer<DesktopUpdateRelease?>();
    backend.checkOverride = () => completion.future;
    final service = updateService(backend);
    final first = service.check();
    await service.check();
    completion.complete(null);
    await first;
    expect(backend.checks, 1);
    service.onClose();
  });
}
