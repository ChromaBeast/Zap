import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zap/shared/services/device/device_installation_identity.dart';

// The fake's failure switches are set per test.
// ignore: must_be_immutable
class _MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final Map<String, String> disk;
  bool failWrites = false;
  bool ignoreWrites = false;
  Future<void>? waitBeforeWrite;

  _MemoryPreferences(this.disk);

  @override
  Future<String?> getString(String key) async => disk[key];

  @override
  Future<void> setString(String key, String value) async {
    if (waitBeforeWrite != null) await waitBeforeWrite;
    if (failWrites) throw StateError('Disk write failed');
    if (!ignoreWrites) disk[key] = value;
  }
}

void main() {
  test('recreated foreground and background helpers retain the stored identity',
      () async {
    final disk = <String, String>{};
    final foreground = DeviceInstallationIdentity(
        preferences: _MemoryPreferences(disk),
        generateId: () => 'android_first');
    expect(await foreground.getOrCreate(), 'android_first');

    final restarted = DeviceInstallationIdentity(
        preferences: _MemoryPreferences(disk),
        generateId: () =>
            throw StateError('Must not generate another identity'));
    expect(await restarted.getOrCreate(), 'android_first');
    expect(await restarted.requireExisting(), 'android_first');
  });

  test('OS build metadata changes do not change the installation identity',
      () async {
    final disk = <String, String>{'androidBuild': 'AP4A_old'};
    final first =
        DeviceInstallationIdentity(preferences: _MemoryPreferences(disk));
    final id = await first.getOrCreate();
    disk['androidBuild'] = 'BP4A_new';
    final updated =
        DeviceInstallationIdentity(preferences: _MemoryPreferences(disk));
    expect(await updated.getOrCreate(), id);
    expect(id, startsWith('android_'));
    expect(id, isNot(contains('AP4A')));
  });

  test('different installations receive different identifiers', () async {
    final first =
        DeviceInstallationIdentity(preferences: _MemoryPreferences({}));
    final second =
        DeviceInstallationIdentity(preferences: _MemoryPreferences({}));
    expect(await first.getOrCreate(), isNot(await second.getOrCreate()));
  });

  test('concurrent foreground calls create a single identity', () async {
    final writes = Completer<void>();
    final prefs = _MemoryPreferences({})..waitBeforeWrite = writes.future;
    var generated = 0;
    final identity = DeviceInstallationIdentity(
        preferences: prefs, generateId: () => 'android_${++generated}');
    final first = identity.getOrCreate();
    final second = identity.getOrCreate();
    writes.complete();
    expect(await first, 'android_1');
    expect(await second, 'android_1');
    expect(generated, 1);
  });

  test('background cannot create a competing identity during foreground write',
      () async {
    final disk = <String, String>{};
    final writes = Completer<void>();
    final foregroundPrefs = _MemoryPreferences(disk)
      ..waitBeforeWrite = writes.future;
    final foreground = DeviceInstallationIdentity(
        preferences: foregroundPrefs, generateId: () => 'android_foreground');
    final background = DeviceInstallationIdentity(
        preferences: _MemoryPreferences(disk),
        generateId: () => throw StateError('Background must never create'));
    final registration = foreground.getOrCreate();
    await expectLater(background.requireExisting(), throwsStateError);
    writes.complete();
    await registration;
    expect(await background.requireExisting(), 'android_foreground');
  });

  test('write failure never returns an ephemeral transfer identity', () async {
    final disk = <String, String>{};
    final prefs = _MemoryPreferences(disk)..failWrites = true;
    final identity = DeviceInstallationIdentity(
        preferences: prefs, generateId: () => 'android_persisted');
    await expectLater(identity.getOrCreate(), throwsStateError);
    expect(disk, isEmpty);
    await expectLater(identity.requireExisting(), throwsStateError);
    prefs.failWrites = false;
    expect(await identity.getOrCreate(), 'android_persisted');
  });

  test('unacknowledged persistence is rejected', () async {
    final prefs = _MemoryPreferences({})..ignoreWrites = true;
    final identity = DeviceInstallationIdentity(preferences: prefs);
    await expectLater(identity.getOrCreate(), throwsStateError);
  });

  test('invalid stored identity is rejected instead of silently replaced',
      () async {
    final disk = {
      DeviceInstallationIdentity.preferenceKey: 'invalid/firebase.id'
    };
    final identity =
        DeviceInstallationIdentity(preferences: _MemoryPreferences(disk));
    await expectLater(identity.getOrCreate(), throwsStateError);
    expect(disk.values.single, 'invalid/firebase.id');
  });
}
