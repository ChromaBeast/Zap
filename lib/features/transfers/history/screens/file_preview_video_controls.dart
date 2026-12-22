import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FilePreviewVideoControls extends StatefulWidget {
  final VideoPlayerController controller;

  const FilePreviewVideoControls({
    super.key,
    required this.controller,
  });

  @override
  State<FilePreviewVideoControls> createState() =>
      _FilePreviewVideoControlsState();
}

class _FilePreviewVideoControlsState extends State<FilePreviewVideoControls> {
  bool _visible = true;
  Timer? _hideTimer;
  double _volume = 1.0;

  @override
  void initState() {
    super.initState();
    _volume = widget.controller.value.volume;
    widget.controller.addListener(_onControllerUpdate);
    _startHideTimer();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerUpdate);
    _hideTimer?.cancel();
    super.dispose();
  }

  void _onControllerUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && widget.controller.value.isPlaying) {
        setState(() {
          _visible = false;
        });
      }
    });
  }

  void _toggleVisibility() {
    setState(() {
      _visible = !_visible;
      if (_visible) {
        _startHideTimer();
      }
    });
  }

  void _togglePlay() {
    setState(() {
      if (widget.controller.value.isPlaying) {
        widget.controller.pause();
      } else {
        widget.controller.play();
        _startHideTimer();
      }
    });
  }

  void _toggleMute() {
    setState(() {
      if (_volume > 0) {
        _volume = 0;
        widget.controller.setVolume(0);
      } else {
        _volume = 1.0;
        widget.controller.setVolume(1.0);
      }
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.value;
    final progress = value.duration.inMilliseconds > 0
        ? value.position.inMilliseconds / value.duration.inMilliseconds
        : 0.0;

    return GestureDetector(
      onTap: _toggleVisibility,
      behavior: HitTestBehavior.opaque,
      child: AnimatedOpacity(
        opacity: _visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          color: Colors.black.withValues(alpha: 0.3),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: AppIconButton(
                  size: 72,
                  iconSize: 64,
                  color: Colors.white,
                  backgroundColor: Colors.transparent,
                  icon: value.isPlaying
                      ? LucideIcons.circle_pause
                      : LucideIcons.circle_play,
                  onTap: _togglePlay,
                ),
              ),
              _VideoControlsBar(
                progress: progress,
                value: value,
                formatDuration: _formatDuration,
                controller: widget.controller,
                startHideTimer: _startHideTimer,
                volume: _volume,
                toggleMute: _toggleMute,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoControlsBar extends StatelessWidget {
  const _VideoControlsBar({
    required this.progress,
    required this.value,
    required this.formatDuration,
    required this.controller,
    required this.startHideTimer,
    required this.volume,
    required this.toggleMute,
  });

  final double progress;
  final VideoPlayerValue value;
  final String Function(Duration) formatDuration;
  final VideoPlayerController controller;
  final void Function() startHideTimer;
  final double volume;
  final void Function() toggleMute;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 110,
      left: 16,
      right: 16,
      child: Row(
        children: [
          Text(
            formatDuration(value.position),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 4,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              ),
              child: Slider(
                activeColor: AppTokens.signalBlue,
                inactiveColor: Colors.white30,
                value: progress,
                onChanged: (val) {
                  final seekMs = (val * value.duration.inMilliseconds).toInt();
                  controller.seekTo(Duration(milliseconds: seekMs));
                  startHideTimer();
                },
              ),
            ),
          ),
          Text(
            formatDuration(value.duration),
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          const SizedBox(width: 8),
          AppIconButton(
            icon:
                volume > 0 ? LucideIcons.volume_2 : LucideIcons.volume_x,
            color: Colors.white,
            backgroundColor: Colors.transparent,
            iconSize: 20,
            size: 36,
            onTap: toggleMute,
          ),
        ],
      ),
    );
  }
}
