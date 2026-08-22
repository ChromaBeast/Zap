part of '../notification_service.dart';

class _NotificationIconFactory {
  static const String _appIconAssetPath = AssetDirectory.logoTransparent;
  static const int _iconSize = 128;
  static const int _progressBuckets = 12;
  // Must stay above the number of distinct cache keys the factory can produce
  // (6 animation frames x (_progressBuckets + 1 rounded values + indeterminate)
  // = 84). A smaller cap guarantees eviction mid-transfer and re-renders icons
  // that were already encoded.
  static const int _maxCacheSize = 96;

  static Future<ui.Image>? _baseIconImageFuture;
  static Future<AndroidBitmap<Object>?>? _requestLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _completeLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _warningLargeIconFuture;
  static Future<AndroidBitmap<Object>?>? _errorLargeIconFuture;

  static final Map<String, AndroidBitmap<Object>?> _resolvedProgressBitmaps =
      <String, AndroidBitmap<Object>?>{};
  static final Map<String, Future<AndroidBitmap<Object>?>>
      _progressIconFutures = <String, Future<AndroidBitmap<Object>?>>{};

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
    final normalizedProgress = progress == null
        ? null
        : ((progress.clamp(0.0, 1.0) * _progressBuckets).round() /
                _progressBuckets)
            .toStringAsFixed(2);
    final cacheKey = '${frame % 6}:${normalizedProgress ?? 'indeterminate'}';

    if (_resolvedProgressBitmaps.containsKey(cacheKey)) {
      return Future<AndroidBitmap<Object>?>.value(
          _resolvedProgressBitmaps[cacheKey]);
    }

    if (_progressIconFutures.containsKey(cacheKey)) {
      return _progressIconFutures[cacheKey]!;
    }

    _evictOldestCacheEntriesIfNeeded();

    final future = _renderInProgressLargeIcon(
      frame: frame,
      progress: progress,
    ).then((bitmap) {
      _resolvedProgressBitmaps[cacheKey] = bitmap;
      return bitmap;
    });

    _progressIconFutures[cacheKey] = future;
    return future;
  }

  static void _evictOldestCacheEntriesIfNeeded() {
    if (_progressIconFutures.length >= _maxCacheSize) {
      final keysToRemove =
          _progressIconFutures.keys.take(_maxCacheSize ~/ 4).toList();
      for (final key in keysToRemove) {
        _progressIconFutures.remove(key);
        _resolvedProgressBitmaps.remove(key);
      }
    }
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
              outerRect, -math.pi / 2, progressSweep, false, progressPaint);
        }
        canvas.drawArc(
            outerRect, spinnerStart, spinnerSweep, false, spinnerPaint);

        final inset = rect.width * 0.14;
        final destination = ui.Rect.fromLTWH(
          rect.left + inset,
          rect.top + inset,
          rect.width - inset * 2,
          rect.height - inset * 2,
        );
        canvas.drawImageRect(
          baseImage,
          ui.Rect.fromLTWH(0, 0, baseImage.width.toDouble(),
              baseImage.height.toDouble()),
          destination,
          ui.Paint(),
        );
      });
      if (iconBytes == null) {
        return const DrawableResourceAndroidBitmap('ic_zap_notification');
      }
      return ByteArrayAndroidBitmap(iconBytes);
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
