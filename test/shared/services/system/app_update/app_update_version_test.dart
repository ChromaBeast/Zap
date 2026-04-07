import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/app_update/app_update_version.dart';

void main() {
  test('AppVersion parses semantic versions with build numbers', () {
    final version = AppVersion.parse('1.2.3+45');

    expect(version.major, 1);
    expect(version.minor, 2);
    expect(version.patch, 3);
    expect(version.build, 45);
    expect(version.toString(), '1.2.3+45');
  });

  test('AppVersion compares prereleases and build metadata correctly', () {
    final stable = AppVersion.parse('1.2.3+2');
    final prerelease = AppVersion.parse('1.2.3-beta.1+99');
    final nextPatch = AppVersion.parse('1.2.4');

    expect(prerelease < stable, isTrue);
    expect(stable < nextPatch, isTrue);
    expect(nextPatch > stable, isTrue);
  });
}
