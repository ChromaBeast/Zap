import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';

class MacOSDesktopService extends AppResource {
  MacOSDesktopService({required this.prepareToQuit, MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('zap/macos');

  final Future<void> Function() prepareToQuit;
  final MethodChannel _channel;

  void initialize() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'prepareToQuit') {
        await prepareToQuit();
        return true;
      }
      throw MissingPluginException();
    });
  }

  Future<void> show() => _channel.invokeMethod<void>('show');
  Future<void> installUpdate(String path) async {
    await prepareToQuit();
    await _channel.invokeMethod<bool>('installUpdate', {'path': path});
  }

  @override
  void onClose() {
    _channel.setMethodCallHandler(null);
    super.onClose();
  }
}
