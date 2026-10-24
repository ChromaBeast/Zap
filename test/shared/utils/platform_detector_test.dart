@TestOn('vm')
library;

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';

void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('native runtime gates use actual OS despite theme platform overrides',
      () {
    final mobile = Platform.isAndroid || Platform.isIOS;
    final desktop = Platform.isWindows || Platform.isMacOS || Platform.isLinux;
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(PlatformDetector.isWeb, isFalse);
      expect(PlatformDetector.currentPlatform, platform);
      expect(PlatformDetector.isAndroid, Platform.isAndroid);
      expect(PlatformDetector.isIOS, Platform.isIOS);
      expect(PlatformDetector.isWindows, Platform.isWindows);
      expect(PlatformDetector.isMacOS, Platform.isMacOS);
      expect(PlatformDetector.isLinux, Platform.isLinux);
      expect(PlatformDetector.isMobile, mobile);
      expect(PlatformDetector.isDesktop, desktop);
      expect(CapabilityDetector.hasLanTransportSupport(), mobile || desktop);
      expect(CapabilityDetector.hasNearbyDiscoverySupport(), mobile || desktop);
      expect(CapabilityDetector.hasCameraSupport(), mobile);
      expect(CapabilityDetector.hasBackgroundServiceSupport(), mobile);
      expect(CapabilityDetector.hasFirebaseMessagingSupport(), mobile);
      expect(CapabilityDetector.hasNotificationSupport(), mobile || desktop);
      expect(CapabilityDetector.hasWebRTCSupport(), isTrue);
      expect(CapabilityDetector.hasFilePickerSupport(), isTrue);
    }
  });
}
