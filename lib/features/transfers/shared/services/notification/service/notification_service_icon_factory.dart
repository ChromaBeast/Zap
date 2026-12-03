part of '../notification_service.dart';

/// Status badges for finished (check) and failed (cross) transfers. Progress
/// and request notifications carry no large icon: the small Zap icon already
/// names the app, and the progress bar or file name is the content.
class _NotificationIconFactory {
  static const int _iconSize = 128;

  static Future<AndroidBitmap<Object>?>? _completeLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _errorLargeIconFuture;

  static Future<AndroidBitmap<Object>?> completeLargeIcon() {
    return _completeLargeIconFuture ??= _renderStatusLargeIcon(
      fillColor: const ui.Color(0xFF15803D),
      drawGlyph: (canvas, rect, paint) {
        final tickPath = ui.Path()
          ..moveTo(rect.left + rect.width * 0.28, rect.top + rect.height * 0.54)
          ..lineTo(rect.left + rect.width * 0.45, rect.top + rect.height * 0.7)
          ..lineTo(
              rect.left + rect.width * 0.74, rect.top + rect.height * 0.36);
        canvas.drawPath(tickPath, paint);
      },
    );
  }

  static Future<AndroidBitmap<Object>?> errorLargeIcon() {
    return _errorLargeIconFuture ??= _renderStatusLargeIcon(
      fillColor: _notificationErrorAccent,
      drawGlyph: (canvas, rect, paint) {
        canvas.drawLine(
          ui.Offset(
              rect.left + rect.width * 0.33, rect.top + rect.height * 0.33),
          ui.Offset(
              rect.left + rect.width * 0.67, rect.top + rect.height * 0.67),
          paint,
        );
        canvas.drawLine(
          ui.Offset(
              rect.left + rect.width * 0.67, rect.top + rect.height * 0.33),
          ui.Offset(
              rect.left + rect.width * 0.33, rect.top + rect.height * 0.67),
          paint,
        );
      },
    );
  }

  static Future<AndroidBitmap<Object>?> _renderStatusLargeIcon({
    required ui.Color fillColor,
    required void Function(ui.Canvas canvas, ui.Rect rect, ui.Paint paint)
        drawGlyph,
  }) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final size = _iconSize.toDouble();
      final rect = ui.Rect.fromLTWH(0, 0, size, size);
      canvas.drawCircle(
        rect.center,
        (rect.width / 2) - 6,
        ui.Paint()
          ..color = fillColor
          ..style = ui.PaintingStyle.fill,
      );
      drawGlyph(
        canvas,
        rect,
        ui.Paint()
          ..color = const ui.Color(0xFFFFFFFF)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = ui.StrokeCap.round
          ..strokeJoin = ui.StrokeJoin.round,
      );
      final image = await recorder.endRecording().toImage(_iconSize, _iconSize);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      return bytes == null
          ? null
          : ByteArrayAndroidBitmap(bytes.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
