import 'dart:io';

import 'package:flutter/services.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

/// Saves a received Nearby file payload and returns the saved file's SHA-256.
///
/// On Android the copy and the hash happen in one native pass
/// (`NearbyCopyHandler.kt`), so the file is read once instead of being copied
/// and then read again to verify. Other platforms copy through the plugin and
/// hash afterwards. Every failure throws.
class NearbyNativeFileCopier {
  NearbyNativeFileCopier({
    Nearby? nearby,
    MethodChannel? channel,
    bool? useNativeCopy,
  })  : _nearby = nearby ?? Nearby(),
        _channel = channel ?? const MethodChannel('zap/nearby_copy'),
        _useNativeCopy = useNativeCopy ?? Platform.isAndroid;

  final Nearby _nearby;
  final MethodChannel _channel;
  final bool _useNativeCopy;

  Future<String> copyAndHash(String sourceUri, String destinationPath) async {
    if (_useNativeCopy) {
      final digest = await _channel.invokeMethod<String>('copyAndHash', {
        'sourceUri': sourceUri,
        'destinationPath': destinationPath,
      });
      if (digest == null || digest.isEmpty) {
        throw StateError('Saving the received file returned no checksum.');
      }
      return digest;
    }
    final copied =
        await _nearby.copyFileAndDeleteOriginal(sourceUri, destinationPath);
    if (!copied) throw StateError('Could not save the received file.');
    final digest = await TransferChecksum.sha256ForFilePath(destinationPath);
    if (digest == null) throw StateError('The saved file could not be read.');
    return digest;
  }

  /// Deletes a received payload that will not be saved. On Android it is a
  /// `content://` URI, which only the native content resolver can delete.
  Future<void> discard(String sourceUri) async {
    if (_useNativeCopy) {
      await _channel.invokeMethod<void>('discard', {'sourceUri': sourceUri});
      return;
    }
    final file = File(sourceUri);
    if (await file.exists()) await file.delete();
  }
}
