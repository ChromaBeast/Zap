import 'dart:async';

import 'package:get_storage/get_storage.dart';

/// Decides whether an incoming offer is safe to accept without asking.
///
/// Pure and side-effect free. Offers with executable-looking files, or that are
/// unusually large, always get the accept dialog even for trusted senders.
class AutoAcceptGuard {
  const AutoAcceptGuard._();

  /// Largest total size that may be accepted without a prompt.
  static const maxAutoAcceptBytes = 1024 * 1024 * 1024; // 1 GiB

  /// Largest file count that may be accepted without a prompt.
  static const maxAutoAcceptFiles = 50;

  static const riskyExtensions = <String>{
    'apk',
    'xapk',
    'apks',
    'aab',
    'exe',
    'msi',
    'msix',
    'bat',
    'cmd',
    'ps1',
    'psm1',
    'scr',
    'lnk',
    'jar',
    'vbs',
    'vbe',
    'js',
    'jse',
    'wsf',
    'sh',
    'app',
    'dmg',
    'pkg',
    'com',
    'dll',
    'reg',
    'hta',
    'cpl',
    'pif',
    'appx',
    'deb',
    'rpm',
    'command',
    // Bundles, installers and disk images.
    'msixbundle',
    'appxbundle',
    'appinstaller',
    'msp',
    'msu',
    'mst',
    'apkm',
    'mpkg',
    'iso',
    'img',
    'vhd',
    'vhdx',
    'appimage',
    'run',
    // Shortcuts and settings files that start something when opened.
    'url',
    'webloc',
    'inetloc',
    'fileloc',
    'desktop',
    'msc',
    'scf',
    'inf',
    'settingcontent-ms',
    'application',
    'gadget',
    'jnlp',
    'chm',
    // Scripts.
    'ws',
    'wsh',
    'wsc',
    'sct',
    'ps1xml',
    'psc1',
    'bash',
    'csh',
    'ksh',
    'zsh',
    'fish',
    'py',
    'pyw',
    'pyz',
    'rb',
    'pl',
    'tool',
    'terminal',
    'workflow',
    'action',
    'scpt',
    'scptd',
    'applescript',
  };

  /// True when [fileName]'s last extension is on the risky list.
  static bool isRiskyFileName(String fileName) {
    // Windows ignores trailing dots and spaces ("a.exe. " still runs).
    final name = fileName
        .replaceAll('\\', '/')
        .split('/')
        .last
        .replaceAll(RegExp(r'[\s.]+$'), '')
        .toLowerCase();
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return false;
    return riskyExtensions.contains(name.substring(dot + 1));
  }

  static bool hasRiskyFile(Iterable<String> fileNames) =>
      fileNames.any(isRiskyFileName);

  static bool exceedsLimits(
          {required int fileCount, required int totalBytes}) =>
      fileCount > maxAutoAcceptFiles || totalBytes > maxAutoAcceptBytes;

  /// True when the offer may skip the accept dialog.
  static bool canAutoAccept({
    required Iterable<String> fileNames,
    required int totalBytes,
  }) {
    final names = fileNames.toList(growable: false);
    return !hasRiskyFile(names) &&
        !exceedsLimits(fileCount: names.length, totalBytes: totalBytes);
  }
}

/// What each sender has had accepted without a prompt lately.
///
/// [AutoAcceptGuard] limits one offer. Without a running total a sender could
/// split any amount into offers that each stay below the limit. Kept in
/// [storage], so restarting the app does not start a new hour.
class AutoAcceptLedger {
  AutoAcceptLedger({GetStorage? storage, DateTime Function()? clock})
      : _storage = storage,
        _clock = clock ?? DateTime.now {
    _load();
  }

  static const window = Duration(hours: 1);
  static const _storageKey = 'receive.autoAccepted.v1';

  final GetStorage? _storage;
  final DateTime Function() _clock;
  final Map<String, List<_AutoAccepted>> _accepted = {};

  /// Counts an offer against [senderUid]'s hourly allowance and returns what
  /// [release] needs to take it back. Null, and nothing is counted, when it
  /// would go over; the user is asked instead.
  Object? tryReserve(
    String senderUid, {
    required int fileCount,
    required int totalBytes,
  }) {
    _dropExpired();
    final recent = _accepted[senderUid] ?? const <_AutoAccepted>[];
    final files = recent.fold<int>(fileCount, (sum, e) => sum + e.files);
    final bytes = recent.fold<int>(totalBytes, (sum, e) => sum + e.bytes);
    if (AutoAcceptGuard.exceedsLimits(fileCount: files, totalBytes: bytes)) {
      return null;
    }
    final entry = _AutoAccepted(_clock(), fileCount, totalBytes);
    _accepted.putIfAbsent(senderUid, () => []).add(entry);
    _save();
    return entry;
  }

  /// Takes back exactly the [reservation] that [tryReserve] returned, when its
  /// offer was not accepted in the end.
  void release(Object reservation) {
    for (final entries in _accepted.values) {
      final index =
          entries.indexWhere((entry) => identical(entry, reservation));
      if (index < 0) continue;
      entries.removeAt(index);
      _save();
      return;
    }
  }

  void _dropExpired() {
    final now = _clock();
    // Either direction: a clock set back must not keep an entry for ever.
    for (final entries in _accepted.values) {
      entries.removeWhere((entry) => now.difference(entry.at).abs() >= window);
    }
    _accepted.removeWhere((_, entries) => entries.isEmpty);
  }

  void _load() {
    final raw = _storage?.read<Map<dynamic, dynamic>>(_storageKey);
    raw?.forEach((senderUid, entries) {
      if (senderUid is! String || entries is! List) return;
      _accepted[senderUid] = [
        for (final entry in entries)
          if (entry is List && entry.length == 3 && entry.every((e) => e is int))
            _AutoAccepted(
              DateTime.fromMillisecondsSinceEpoch(entry[0] as int),
              entry[1] as int,
              entry[2] as int,
            ),
      ];
    });
  }

  void _save() {
    final storage = _storage;
    if (storage == null) return;
    unawaited(storage.write(_storageKey, {
      for (final MapEntry(key: senderUid, value: entries) in _accepted.entries)
        senderUid: [
          for (final entry in entries)
            [entry.at.millisecondsSinceEpoch, entry.files, entry.bytes],
        ],
    }));
  }
}

class _AutoAccepted {
  const _AutoAccepted(this.at, this.files, this.bytes);

  final DateTime at;
  final int files;
  final int bytes;
}
