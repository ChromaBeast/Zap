enum PlatformStatus { supported, platformSpecific, unsupported, untested }

extension PlatformStatusLabel on PlatformStatus {
  String get label {
    switch (this) {
      case PlatformStatus.supported:
        return 'Supported';
      case PlatformStatus.platformSpecific:
        return 'Platform-Specific';
      case PlatformStatus.unsupported:
        return 'Unsupported';
      case PlatformStatus.untested:
        return 'Untested';
    }
  }
}

class PlatformSupport {
  const PlatformSupport(this.status, this.note);

  final PlatformStatus status;
  final String note;

  Map<String, dynamic> toJson() => {'status': status.name, 'note': note};
}

class FeatureCompatibility {
  const FeatureCompatibility({
    required this.name,
    required this.android,
    required this.ios,
    required this.windows,
  });

  final String name;
  final PlatformSupport android;
  final PlatformSupport ios;
  final PlatformSupport windows;

  Map<String, dynamic> toJson() => {
        'android': android.toJson(),
        'ios': ios.toJson(),
        'windows': windows.toJson(),
      };
}

FeatureCompatibility feature(
  String name, {
  required PlatformSupport android,
  required PlatformSupport ios,
  required PlatformSupport windows,
}) {
  return FeatureCompatibility(
    name: name,
    android: android,
    ios: ios,
    windows: windows,
  );
}

PlatformSupport supported(String note) {
  return PlatformSupport(PlatformStatus.supported, note);
}

PlatformSupport platformSpecific(String note) {
  return PlatformSupport(PlatformStatus.platformSpecific, note);
}

PlatformSupport unsupported(String note) {
  return PlatformSupport(PlatformStatus.unsupported, note);
}
