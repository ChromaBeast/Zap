part of '../notification_service.dart';

class _NotificationIconFactory {
  static const String _appIconAssetPath = AssetDirectory.logoTransparent;
  static const int _iconSize = 128;

  static Future<ui.Image>? _baseIconImageFuture;
  static Future<AndroidBitmap<Object>?>? _requestLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _completeLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _warningLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _errorLargeIconFuture;

  static Future<AndroidBitmap<Object>?> requestLargeIcon() {
    return _requestLargeIconFuture ??= _loadRequestLargeIcon();
  }

  static Future<AndroidBitmap<Object>?> completeLargeIcon() {
    return _completeLargeIconFuture ??= _renderCompleteLargeIcon();
  }

  static Future<AndroidBitmap<Object>?> warningLargeIcon() {
    return _warningLargeIconFuture ??= _renderStatusLargeIcon(
      fillColor: const ui.Color(0xFFD97706),
      strokeColor: const ui.Color(0xFFFFFFFF),
      drawGlyph: (canvas, rect, paint) {
        final centerX = rect.center.dx;
        canvas.drawLine(
          ui.Offset(centerX, rect.top + rect.height * 0.26),
          ui.Offset(centerX, rect.top + rect.height * 0.62),
          paint,
        );
        canvas.drawPoints(
          ui.PointMode.points,
          [ui.Offset(centerX, rect.top + rect.height * 0.76)],
          paint,
        );
      },
    );
  }

  static Future<AndroidBitmap<Object>?> errorLargeIcon() {
    return _errorLargeIconFuture ??= _renderStatusLargeIcon(
      fillColor: const ui.Color(0xFFB91C1C),
      strokeColor: const ui.Color(0xFFFFFFFF),
      drawGlyph: (canvas, rect, paint) {
        canvas.drawLine(
          ui.Offset(rect.left + rect.width * 0.3, rect.top + rect.height * 0.3),
          ui.Offset(rect.left + rect.width * 0.7, rect.top + rect.height * 0.7),
          paint,
        );
        canvas.drawLine(
          ui.Offset(rect.left + rect.width * 0.7, rect.top + rect.height * 0.3),
          ui.Offset(rect.left + rect.width * 0.3, rect.top + rect.height * 0.7),
          paint,
        );
      },
    );
  }

  static Future<AndroidBitmap<Object>?> inProgressLargeIcon({
    required int frame,
    required double? progress,
  }) {
    return requestLargeIcon();
  }

  static Future<AndroidBitmap<Object>?> _loadRequestLargeIcon() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final data = await rootBundle.load(_appIconAssetPath);
      return ByteArrayAndroidBitmap(data.buffer.asUint8List());
    } catch (_) {
      return const DrawableResourceAndroidBitmap('ic_zap_notification');
    }
  }

  static Future<AndroidBitmap<Object>?> _renderCompleteLargeIcon() async {
    return _renderStatusLargeIcon(
      fillColor: const ui.Color(0xFF17A34A),
      strokeColor: const ui.Color(0xFFFFFFFF),
      drawGlyph: (canvas, rect, paint) {
        final tickPath = ui.Path()
          ..moveTo(rect.left + rect.width * 0.28, rect.top + rect.height * 0.54)
          ..lineTo(rect.left + rect.width * 0.45, rect.top + rect.height * 0.7)
          ..lineTo(
            rect.left + rect.width * 0.74,
            rect.top + rect.height * 0.36,
          );
        canvas.drawPath(tickPath, paint);
      },
    );
  }

  static Future<AndroidBitmap<Object>?> _renderStatusLargeIcon({
    required ui.Color fillColor,
    required ui.Color strokeColor,
    required void Function(ui.Canvas canvas, ui.Rect rect, ui.Paint paint)
        drawGlyph,
  }) async {
    try {
      final iconBytes = await _renderIcon((canvas, rect, _) {
        final circlePaint = ui.Paint()
          ..color = fillColor
          ..style = ui.PaintingStyle.fill;
        final tickPaint = ui.Paint()
          ..color = strokeColor
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = ui.StrokeCap.round
          ..strokeJoin = ui.StrokeJoin.round;

        canvas.drawCircle(rect.center, (rect.width / 2) - 6, circlePaint);
        drawGlyph(canvas, rect, tickPaint);
      });
      if (iconBytes == null) {
        return const DrawableResourceAndroidBitmap('ic_zap_notification');
      }
      return ByteArrayAndroidBitmap(iconBytes);
    } catch (_) {
      return const DrawableResourceAndroidBitmap('ic_zap_notification');
    }
  }

  static Future<Uint8List?> _renderIcon(
    FutureOr<void> Function(ui.Canvas canvas, ui.Rect rect, ui.Image baseImage)
        painter,
  ) async {
    final baseImage = await _loadBaseIconImage();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final rect = ui.Rect.fromLTWH(0, 0, _iconSize.toDouble(), _iconSize.toDouble());

    await painter(canvas, rect, baseImage);

    final renderedImage =
        await recorder.endRecording().toImage(_iconSize, _iconSize);
    final byteData =
        await renderedImage.toByteData(format: ui.ImageByteFormat.png);
    renderedImage.dispose();
    return byteData?.buffer.asUint8List();
  }

  static Future<ui.Image> _loadBaseIconImage() {
    return _baseIconImageFuture ??= () async {
      WidgetsFlutterBinding.ensureInitialized();
      final data = await rootBundle.load(_appIconAssetPath);
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(),
        targetWidth: _iconSize,
        targetHeight: _iconSize,
      );
      final frame = await codec.getNextFrame();
      return frame.image;
    }();
  }
}
