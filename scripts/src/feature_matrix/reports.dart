import 'dart:convert';
import 'dart:io';

import 'models.dart';

String buildMarkdownReport(List<FeatureCompatibility> features) {
  final android = _summarize(features.map((feature) => feature.android.status));
  final ios = _summarize(features.map((feature) => feature.ios.status));
  final windows = _summarize(features.map((feature) => feature.windows.status));
  final buffer = StringBuffer()
    ..writeln('# UniShare Feature Compatibility Matrix')
    ..writeln()
    ..writeln('Generated: ${DateTime.now().toIso8601String()}')
    ..writeln()
    ..writeln('## Legend')
    ..writeln()
    ..writeln('- Supported')
    ..writeln('- Platform-Specific')
    ..writeln('- Unsupported')
    ..writeln()
    ..writeln('## Feature Matrix')
    ..writeln()
    ..writeln('| Feature | Android | iOS | Windows | Notes |')
    ..writeln('| --- | --- | --- | --- | --- |');

  for (final feature in features) {
    buffer.writeln(
      '| ${feature.name} | ${feature.android.status.label} | '
      '${feature.ios.status.label} | ${feature.windows.status.label} | '
      '${_notes(feature)} |',
    );
  }

  buffer
    ..writeln()
    ..writeln('## Summary')
    ..writeln()
    ..writeln('Total features analyzed: ${features.length}')
    ..writeln()
    ..writeln('### Platform Support Summary')
    ..writeln()
    ..writeln(
        '- Android: ${android.supported}/${features.length} fully supported')
    ..writeln('- iOS: ${ios.supported}/${features.length} fully supported')
    ..writeln(
        '- Windows: ${windows.supported}/${features.length} fully supported');

  return buffer.toString();
}

String buildJsonReport(List<FeatureCompatibility> features) {
  final payload = {
    'generatedAt': DateTime.now().toIso8601String(),
    'totalFeatures': features.length,
    'features': {
      for (final feature in features) feature.name: feature.toJson(),
    },
  };
  return const JsonEncoder.withIndent('  ').convert(payload);
}

void printSummary(List<FeatureCompatibility> features) {
  final summaries = {
    'Android': _summarize(features.map((feature) => feature.android.status)),
    'iOS': _summarize(features.map((feature) => feature.ios.status)),
    'Windows': _summarize(features.map((feature) => feature.windows.status)),
  };

  stdout.writeln('Summary');
  stdout.writeln('-------');
  for (final entry in summaries.entries) {
    stdout.writeln(entry.key);
    stdout.writeln('  Supported: ${entry.value.supported}');
    stdout.writeln('  Platform-Specific: ${entry.value.platformSpecific}');
    stdout.writeln('  Unsupported: ${entry.value.unsupported}');
    stdout.writeln('  Untested: ${entry.value.untested}');
  }
  stdout.writeln();
}

String _notes(FeatureCompatibility feature) {
  return 'Android: ${feature.android.note}; iOS: ${feature.ios.note}; '
      'Windows: ${feature.windows.note}';
}

PlatformSummary _summarize(Iterable<PlatformStatus> statuses) {
  final summary = PlatformSummary();
  for (final status in statuses) {
    summary.add(status);
  }
  return summary;
}

class PlatformSummary {
  int supported = 0;
  int platformSpecific = 0;
  int unsupported = 0;
  int untested = 0;

  void add(PlatformStatus status) {
    switch (status) {
      case PlatformStatus.supported:
        supported++;
      case PlatformStatus.platformSpecific:
        platformSpecific++;
      case PlatformStatus.unsupported:
        unsupported++;
      case PlatformStatus.untested:
        untested++;
    }
  }
}
