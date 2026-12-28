import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:zap/shared/state/zap.dart';

/// Rejects shared files that live in Zap's own private storage.
///
/// On Android any app can send Zap a share, and a `file://` link or a hostile
/// content provider can name one of Zap's own files (its database, keys or
/// preferences), which would then be offered to a recipient. Only the cache
/// is allowed there, because the share plugin copies incoming content to it.
class SharedPathGuard {
  const SharedPathGuard({required this.privateRoot, required this.cacheRoot});

  /// Resolved path of the app's private data directory.
  final String privateRoot;

  /// Resolved path of the app's cache directory.
  final String cacheRoot;

  /// Null on platforms where another app cannot hand Zap a raw path.
  static Future<SharedPathGuard?> forPlatform() async {
    if (!AppPlatform.isAndroid) return null;
    final files = await getApplicationSupportDirectory();
    final cache = await getTemporaryDirectory();
    return SharedPathGuard(
      privateRoot: await files.parent.resolveSymbolicLinks(),
      cacheRoot: await cache.resolveSymbolicLinks(),
    );
  }

  /// Whether [path] may be shared. Links are followed first, so a link outside
  /// the private directory cannot point into it.
  bool allows(String path) {
    final String resolved;
    try {
      resolved = File(path).resolveSymbolicLinksSync();
    } on FileSystemException catch (e) {
      Zap.log('SharedPathGuard: cannot resolve a shared path: ${e.message}');
      return false;
    }
    if (p.isWithin(cacheRoot, resolved)) return true;
    return !p.equals(privateRoot, resolved) &&
        !p.isWithin(privateRoot, resolved);
  }
}
