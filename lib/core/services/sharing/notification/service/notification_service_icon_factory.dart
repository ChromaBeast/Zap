part of '../notification_service.dart';

class _NotificationIconFactory {
  static const String _appIconAssetPath =
      'assets/icons/unishare_logo_transparent.png';
  static const int _iconSize = 128;
  static const int _progressBuckets = 12;

  static Future<ui.Image>? _baseIconImageFuture;
  static Future<AndroidBitmap<Object>?>? _requestLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _completeLargeIconFuture;
  static final Map<String, Future<AndroidBitmap<Object>?>>
      _progressIconFutures = <String, Future<AndroidBitmap<Object>?>>{};

  static Future<AndroidBitmap<Object>?> requestLargeIcon() {
    return _requestLargeIconFuture ??= _loadRequestLargeIcon();
  }

  static Future<AndroidBitmap<Object>?> completeLargeIcon() {
    return _completeLargeIconFuture ??= _renderCompleteLargeIcon();
  }

  static Future<AndroidBitmap<Object>?> inProgressLargeIcon({
    required int frame,
    required double? progress,
  }) {
    final normalizedProgress = progress == null
        ? null
        : ((progress.clamp(0.0, 1.0) * _progressBuckets).round() /
                _progressBuckets)
            .toStringAsFixed(2);
    final cacheKey = '${frame % 6}:${normalizedProgress ?? 'indeterminate'}';
    return _progressIconFutures.putIfAbsent(
      cacheKey,
      () => _renderInProgressLargeIcon(
        frame: frame,
        progress: progress,
      ),
    );
  }

  static Future<AndroidBitmap<Object>?> _loadRequestLargeIcon() async {
    try {
      WidgetsFlutterBinding.ensureInitialized();
      final data = await rootBundle.load(_appIconAssetPath);
      return ByteArrayAndroidBitmap(data.buffer.asUint8List());
    } catch (_) {
      return const DrawableResourceAndroidBitmap('ic_unishare_notification');
    }
  }

  static Future<AndroidBitmap<Object>?> _renderInProgressLargeIcon({
    required int frame,
    required double? progress,
  }) async {
    try {
      final iconBytes = await _renderIcon((canvas, rect, baseImage) {
        final outerRect = rect.deflate(6);
        final spinnerStart = -math.pi / 2 + ((frame % 6) * math.pi / 3);
        final spinnerSweep = math.pi / 2.6;
        final progressSweep = (progress?.clamp(0.0, 1.0) ?? 0.0) * math.pi * 2;

        final trackPaint = ui.Paint()
          ..color = const ui.Color(0x302563EB)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = ui.StrokeCap.round;
        final progressPaint = ui.Paint()
          ..color = const ui.Color(0x9917A34A)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = ui.StrokeCap.round;
        final spinnerPaint = ui.Paint()
          ..color = const ui.Color(0xFF2563EB)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = ui.StrokeCap.round;

        canvas.drawArc(outerRect, 0, math.pi * 2, false, trackPaint);
        if (progressSweep > 0) {
          canvas.drawArc(
            outerRect,
            -math.pi / 2,
            progressSweep,
            false,
            progressPaint,
          );
        }
        canvas.drawArc(
          outerRect,
          spinnerStart,
          spinnerSweep,
          false,
          spinnerPaint,
        );

        final inset = rect.width * 0.14;
        final destination = ui.Rect.fromLTWH(
          rect.left + inset,
          rect.top + inset,
          rect.width - inset * 2,
          rect.height - inset * 2,
        );
        canvas.drawImageRect(
          baseImage,
          ui.Rect.fromLTWH(
            0,
            0,
            baseImage.width.toDouble(),
            baseImage.height.toDouble(),
          ),
          destination,
          ui.Paint(),
        );
      });
      if (iconBytes == null) {
        return const DrawableResourceAndroidBitmap('ic_unishare_notification');
      }
      return ByteArrayAndroidBitmap(iconBytes);
    } catch (_) {
      return const DrawableResourceAndroidBitmap('ic_unishare_notification');
    }
  }

  static Future<AndroidBitmap<Object>?> _renderCompleteLargeIcon() async {
    try {
      final iconBytes = await _renderIcon((canvas, rect, _) {
        final circlePaint = ui.Paint()
          ..color = const ui.Color(0xFF17A34A)
          ..style = ui.PaintingStyle.fill;
        final tickPaint = ui.Paint()
          ..color = const ui.Color(0xFFFFFFFF)
          ..style = ui.PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = ui.StrokeCap.round
          ..strokeJoin = ui.StrokeJoin.round;
        final radius = rect.width / 2;

        canvas.drawCircle(rect.center, radius - 6, circlePaint);
        final tickPath = ui.Path()
          ..moveTo(rect.left + rect.width * 0.28, rect.top + rect.height * 0.54)
          ..lineTo(rect.left + rect.width * 0.45, rect.top + rect.height * 0.7)
          ..lineTo(
            rect.left + rect.width * 0.74,
            rect.top + rect.height * 0.36,
          );
        canvas.drawPath(tickPath, tickPaint);
      });
      if (iconBytes == null) {
        return const DrawableResourceAndroidBitmap('ic_unishare_notification');
      }
      return ByteArrayAndroidBitmap(iconBytes);
    } catch (_) {
      return const DrawableResourceAndroidBitmap('ic_unishare_notification');
    }
  }

  static Future<Uint8List?> _renderIcon(
    FutureOr<void> Function(ui.Canvas canvas, ui.Rect rect, ui.Image baseImage)
        painter,
  ) async {
    final baseImage = await _loadBaseIconImage();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    final rect = ui.Rect.fromLTWH(
      0,
      0,
      _iconSize.toDouble(),
      _iconSize.toDouble(),
    );

    await painter(canvas, rect, baseImage);

    final renderedImage = await recorder.endRecording().toImage(
          _iconSize,
          _iconSize,
        );
    final byteData = await renderedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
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
