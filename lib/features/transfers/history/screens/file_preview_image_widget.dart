import 'dart:io';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/transfers/history/widgets/bounded_file_image.dart';

class FilePreviewImageWidget extends StatefulWidget {
  final String filePath;

  const FilePreviewImageWidget({
    super.key,
    required this.filePath,
  });

  @override
  State<FilePreviewImageWidget> createState() => _FilePreviewImageWidgetState();
}

class _FilePreviewImageWidgetState extends State<FilePreviewImageWidget> {
  final _transformationController = TransformationController();
  TapDownDetails? _doubleTapDetails;
  bool _fullResolution = false;

  /// Zoom level past which the full-resolution image replaces the
  /// screen-sized one.
  static const double fullResolutionScale = 1.5;

  /// Longest side decoded when zoomed in. Sharp at the maximum zoom, and small
  /// enough (64 MB) for a low-memory phone.
  static const int maxDecodedSide = 4096;

  @override
  void initState() {
    super.initState();
    _transformationController.addListener(_onTransformChanged);
  }

  @override
  void dispose() {
    _transformationController
      ..removeListener(_onTransformChanged)
      ..dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final wantFull = _transformationController.value.getMaxScaleOnAxis() >
        fullResolutionScale;
    if (wantFull != _fullResolution) setState(() => _fullResolution = wantFull);
  }

  ImageProvider _provider(BuildContext context) {
    final file = BoundedFileImage(File(widget.filePath));
    if (_fullResolution) {
      return ResizeImage(
        file,
        width: maxDecodedSide,
        height: maxDecodedSide,
        policy: ResizeImagePolicy.fit,
      );
    }
    final mq = MediaQuery.of(context);
    return ResizeImage(
      file,
      width: (mq.size.width * mq.devicePixelRatio).round(),
      height: (mq.size.height * mq.devicePixelRatio).round(),
      policy: ResizeImagePolicy.fit,
    );
  }

  void _handleDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      setState(() {
        _transformationController.value = Matrix4.identity();
      });
    } else {
      final position = _doubleTapDetails?.localPosition ?? Offset.zero;
      setState(() {
        _transformationController.value = Matrix4.translationValues(
                -position.dx * 1.5, -position.dy * 1.5, 0.0) *
            Matrix4.diagonal3Values(2.5, 2.5, 1.0);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTapDown: (d) => _doubleTapDetails = d,
      onDoubleTap: _handleDoubleTap,
      child: InteractiveViewer(
        transformationController: _transformationController,
        maxScale: 4.0,
        child: Image(
          image: _provider(context),
          fit: BoxFit.contain,
          // Keep the low-res frame on screen while the full one decodes.
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) =>
              const Center(child: Icon(LucideIcons.image, size: 48)),
        ),
      ),
    );
  }
}
