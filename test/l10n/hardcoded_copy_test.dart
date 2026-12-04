import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Visible text goes through AppCopy so every language gets it. This fails on
/// an English literal passed straight to a widget's text or label.
void main() {
  test('screens and widgets have no hardcoded English labels', () {
    final literal = RegExp(
      r"""(?:Text\(\s*|\b(?:label|title|subtitle|headline|subtext|actionLabel|hint|hintText|tooltip|message|primaryActionLabel|secondaryActionLabel|primaryLabel|secondaryLabel|titleText|contentText|emptyMessage|successMessage|completedSubtitle|estimatedTime|barrierLabel|dialogTitle):\s*)'([A-Z][a-z]+[^'$]*)'""",
    );
    final found = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File ||
          !file.path.endsWith('.dart') ||
          file.path.endsWith('.g.dart') ||
          file.path.contains(
              '${Platform.pathSeparator}l10n${Platform.pathSeparator}')) {
        continue;
      }
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trimLeft();
        if (line.startsWith('//')) continue;
        for (final match in literal.allMatches(lines[i])) {
          found.add('${file.path}:${i + 1}: ${match[1]}');
        }
      }
    }
    expect(found, isEmpty,
        reason: 'Add these to lib/l10n/app_en.arb and use AppCopy.text');
  });
}
