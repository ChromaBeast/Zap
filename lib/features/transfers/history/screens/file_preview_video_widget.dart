import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:zap/core/widgets/widgets.dart';

import 'package:zap/features/transfers/history/screens/file_preview_video_controls.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FilePreviewVideoWidget extends StatefulWidget {
  final String filePath;

  const FilePreviewVideoWidget({
    super.key,
    required this.filePath,
  });

  @override
  State<FilePreviewVideoWidget> createState() => _FilePreviewVideoWidgetState();
}

class _FilePreviewVideoWidgetState extends State<FilePreviewVideoWidget> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      _controller = VideoPlayerController.file(File(widget.filePath));
      await _controller.initialize();
      if (mounted) {
        setState(() {
          _initialized = true;
        });
        await _controller.play();
        await _controller.setLooping(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(LucideIcons.circle_exclamation_point,
                  color: Colors.red, size: 48),
              const SizedBox(height: 12),
              Text(
                AppCopy.text('ui927aaf9a'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    if (!_initialized) {
      return const Center(child: AppProgressIndicator());
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
        ),
        Positioned.fill(
          child: FilePreviewVideoControls(controller: _controller),
        ),
      ],
    );
  }
}
