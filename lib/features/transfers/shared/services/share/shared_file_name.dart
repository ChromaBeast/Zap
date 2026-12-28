import 'dart:io';

/// Ending that Android's `SharedIntentGuard` adds to a shared file without an
/// extension, because the share plugin would otherwise rename the file. Keep
/// both the same.
const sharedNoExtensionMarker = '.zapnoext';

/// Gives a shared file at [path] its own name back and returns its path.
String restoreSharedFileName(String path) {
  if (!path.endsWith(sharedNoExtensionMarker)) return path;
  final restored =
      path.substring(0, path.length - sharedNoExtensionMarker.length);
  try {
    return File(path).renameSync(restored).path;
  } on FileSystemException {
    // Already renamed when the same share is delivered a second time.
    return File(restored).existsSync() ? restored : path;
  }
}
