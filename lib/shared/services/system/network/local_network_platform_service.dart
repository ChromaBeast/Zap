import 'package:flutter/services.dart';

class LocalNetworkPlatformService {
  static const MethodChannel _channel = MethodChannel('AppResources/local_network');

  static Future<void> acquireMulticastLock() async {
    await _channel.invokeMethod<void>('acquireMulticastLock');
  }

  static Future<void> releaseMulticastLock() async {
    await _channel.invokeMethod<void>('releaseMulticastLock');
  }
}
