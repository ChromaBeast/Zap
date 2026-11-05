import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';

class MacOSDesktopService extends AppResource {
  MacOSDesktopService({required this.prepareToQuit, MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('zap/macos');

  final Future<void> Function() prepareToQuit;
  final MethodChannel _channel;

  /// Menu-bar commands; set by the main screen while it is mounted.
  ValueChanged<int>? onNavigate;
  VoidCallback? onSendFiles;
  VoidCallback? onSettings;

  void initialize() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'prepareToQuit') {
        await prepareToQuit();
        return true;
      }
      switch (call.method) {
        case 'navigate':
          onNavigate?.call((call.arguments as Map)['index'] as int);
          return null;
        case 'sendFiles':
          onSendFiles?.call();
          return null;
        case 'openSettings':
          onSettings?.call();
          return null;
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
