final class AppVersion implements Comparable<AppVersion> {
  const AppVersion({
    required this.major,
    required this.minor,
    required this.patch,
    this.preRelease = const [],
    this.build,
  });

  final int major;
  final int minor;
  final int patch;
  final List<String> preRelease;
  final int? build;

  bool get hasPreRelease => preRelease.isNotEmpty;

  factory AppVersion.parse(String raw) {
    final value = raw.trim();
    final match = RegExp(
      r'^v?(\d+)(?:\.(\d+))?(?:\.(\d+))?(?:-([0-9A-Za-z.-]+))?(?:\+([0-9A-Za-z.-]+))?$',
    ).firstMatch(value);
    if (match == null) {
      throw FormatException('Invalid version string: $raw');
    }

    int parseGroup(int index, {int defaultValue = 0}) {
      final group = match.group(index);
      return group == null ? defaultValue : int.parse(group);
    }

    final buildGroup = match.group(5);
    final build = buildGroup != null && RegExp(r'^\d+$').hasMatch(buildGroup)
        ? int.parse(buildGroup)
        : null;

    return AppVersion(
      major: parseGroup(1),
      minor: parseGroup(2),
      patch: parseGroup(3),
      preRelease: match.group(4)?.split('.') ?? const [],
      build: build,
    );
  }

  @override
  int compareTo(AppVersion other) {
    final majorDiff = major.compareTo(other.major);
    if (majorDiff != 0) return majorDiff;
    final minorDiff = minor.compareTo(other.minor);
    if (minorDiff != 0) return minorDiff;
    final patchDiff = patch.compareTo(other.patch);
    if (patchDiff != 0) return patchDiff;

    final preReleaseDiff = _comparePreRelease(preRelease, other.preRelease);
    if (preReleaseDiff != 0) return preReleaseDiff;

    final buildDiff = (build ?? 0).compareTo(other.build ?? 0);
    if (buildDiff != 0) return buildDiff;
    return 0;
  }

  bool operator <(AppVersion other) => compareTo(other) < 0;
  bool operator <=(AppVersion other) => compareTo(other) <= 0;
  bool operator >(AppVersion other) => compareTo(other) > 0;
  bool operator >=(AppVersion other) => compareTo(other) >= 0;

  static int _comparePreRelease(List<String> left, List<String> right) {
    if (left.isEmpty && right.isEmpty) return 0;
    if (left.isEmpty) return 1;
    if (right.isEmpty) return -1;

    final maxLength = left.length > right.length ? left.length : right.length;
    for (var index = 0; index < maxLength; index += 1) {
      if (index >= left.length) return -1;
      if (index >= right.length) return 1;

      final leftPart = left[index];
      final rightPart = right[index];
      final leftNumber = int.tryParse(leftPart);
      final rightNumber = int.tryParse(rightPart);

      if (leftNumber != null && rightNumber != null) {
        final diff = leftNumber.compareTo(rightNumber);
        if (diff != 0) return diff;
        continue;
      }

      if (leftNumber != null) return -1;
      if (rightNumber != null) return 1;

      final diff = leftPart.compareTo(rightPart);
      if (diff != 0) return diff;
    }

    return 0;
  }

  @override
  String toString() {
    final buffer = StringBuffer('$major.$minor.$patch');
    if (preRelease.isNotEmpty) {
      buffer.write('-${preRelease.join('.')}');
    }
    if (build != null) {
      buffer.write('+$build');
    }
    return buffer.toString();
  }
}

extension AppVersionComparison on AppVersion {
  bool isOlderThan(AppVersion other) => compareTo(other) < 0;
  bool isNewerThan(AppVersion other) => compareTo(other) > 0;
}
