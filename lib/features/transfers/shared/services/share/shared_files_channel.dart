import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';

typedef SharedFilesHandler = void Function(List<String> paths,
    {required bool outOfSpace});

/// Files that other Android apps share with Zap. `SharedFilesInbox.kt` copies
/// them to the cache in the background and keeps them until [listen] is called.
class SharedFilesChannel {
  static const channel = MethodChannel('zap/shared_files');

  Future<void> listen(SharedFilesHandler onShared) async {
    channel.setMethodCallHandler((call) async {
      if (call.method != 'shared') throw MissingPluginException();
      _deliver(call.arguments, onShared);
    });
    try {
      final waiting = await channel.invokeListMethod<Object?>('ready');
      for (final share in waiting ?? const <Object?>[]) {
        _deliver(share, onShared);
      }
    } on MissingPluginException {
      // A Shorebird patch can run on an older release, where the share plugin
      // still delivers the files.
      Zap.log('SharedFilesChannel: not available in this release');
    }
  }

  void close() => channel.setMethodCallHandler(null);

  void _deliver(Object? share, SharedFilesHandler onShared) {
    if (share is! Map) return;
    final paths = share['paths'];
    onShared(paths is List ? paths.whereType<String>().toList() : const [],
        outOfSpace: share['outOfSpace'] == true);
  }
}
