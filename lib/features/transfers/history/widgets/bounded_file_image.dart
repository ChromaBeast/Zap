import 'dart:io' show File;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A [FileImage] that refuses pictures with an extreme pixel count.
///
/// A few kilobytes of PNG can declare dimensions that need gigabytes once
/// decoded, so asking for a thumbnail is no protection. Received files come
/// from other people; this reads the size from the header first.
class BoundedFileImage extends FileImage {
  const BoundedFileImage(super.file, {super.scale});

  /// For JPEG, which is scaled down while it is decoded. Above any phone photo
  /// or scan short of a 200-megapixel original.
  static const maxJpegPixels = 120 * 1000 * 1000;

  /// For every other format. These are decoded in full (4 bytes a pixel)
  /// before they are scaled, so this caps one preview at 200 MB.
  static const maxPixels = 50 * 1000 * 1000;

  static bool allows(int width, int height, {bool isJpeg = false}) =>
      width * height <= (isJpeg ? maxJpegPixels : maxPixels);

  @override
  ImageStreamCompleter loadImage(FileImage key, ImageDecoderCallback decode) =>
      super.loadImage(key, (buffer, {getTargetSize}) async {
        try {
          await _checkSize(key.file, buffer);
        } catch (_) {
          // Nothing else will release it once the decoder is not reached.
          buffer.dispose();
          rethrow;
        }
        return decode(buffer, getTargetSize: getTargetSize);
      });

  static Future<void> _checkSize(File file, ui.ImmutableBuffer buffer) async {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final width = descriptor.width;
    final height = descriptor.height;
    descriptor.dispose();
    if (allows(width, height)) return;
    if (allows(width, height, isJpeg: true) && await _isJpeg(file)) return;
    throw StateError('The picture is too large to preview.');
  }

  static Future<bool> _isJpeg(File file) async {
    final head = <int>[];
    await for (final part in file.openRead(0, 2)) {
      head.addAll(part);
    }
    return head.length == 2 && head[0] == 0xFF && head[1] == 0xD8;
  }
}
