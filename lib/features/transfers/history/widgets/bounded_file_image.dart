import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// A [FileImage] that refuses pictures with an extreme pixel count.
///
/// A few kilobytes of PNG can declare dimensions that need gigabytes once
/// decoded, and some formats are decoded in full before they are scaled down,
/// so asking for a thumbnail is no protection. Received files come from other
/// people; this reads the size from the header first.
class BoundedFileImage extends FileImage {
  const BoundedFileImage(super.file, {super.scale});

  /// Above any phone photo or scan short of a 200-megapixel original.
  static const maxPixels = 120 * 1000 * 1000;

  static bool allows(int width, int height) => width * height <= maxPixels;

  @override
  ImageStreamCompleter loadImage(FileImage key, ImageDecoderCallback decode) =>
      super.loadImage(key, (buffer, {getTargetSize}) async {
        final descriptor = await ui.ImageDescriptor.encoded(buffer);
        final fits = allows(descriptor.width, descriptor.height);
        descriptor.dispose();
        if (!fits) {
          buffer.dispose();
          throw StateError('The picture is too large to preview.');
        }
        return decode(buffer, getTargetSize: getTargetSize);
      });
}
