import 'dart:io';
import 'package:material_ui/material_ui.dart';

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
        child: Image.file(
          File(widget.filePath),
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
