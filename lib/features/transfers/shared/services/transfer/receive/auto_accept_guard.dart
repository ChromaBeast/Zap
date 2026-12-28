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
/// split any amount into offers that each stay below the limit.
class AutoAcceptLedger {
  AutoAcceptLedger({DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const window = Duration(hours: 1);

  final DateTime Function() _clock;
  final Map<String, List<_AutoAccepted>> _accepted = {};

  /// Counts an offer against [senderUid]'s hourly allowance. False, and
  /// nothing is counted, when it would go over; the user is asked instead.
  bool tryReserve(
    String senderUid, {
    required int fileCount,
    required int totalBytes,
  }) {
    final now = _clock();
    final recent = _accepted.putIfAbsent(senderUid, () => [])
      ..removeWhere((entry) => now.difference(entry.at) >= window);
    final files = recent.fold<int>(fileCount, (sum, e) => sum + e.files);
    final bytes = recent.fold<int>(totalBytes, (sum, e) => sum + e.bytes);
    if (AutoAcceptGuard.exceedsLimits(fileCount: files, totalBytes: bytes)) {
      return false;
    }
    recent.add(_AutoAccepted(now, fileCount, totalBytes));
    return true;
  }
}

class _AutoAccepted {
  const _AutoAccepted(this.at, this.files, this.bytes);

  final DateTime at;
  final int files;
  final int bytes;
}
