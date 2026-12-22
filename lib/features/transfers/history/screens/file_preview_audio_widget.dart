import 'package:material_ui/material_ui.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class FilePreviewAudioWidget extends StatefulWidget {
  final String filePath;

  const FilePreviewAudioWidget({
    super.key,
    required this.filePath,
  });

  @override
  State<FilePreviewAudioWidget> createState() => _FilePreviewAudioWidgetState();
}

class _FilePreviewAudioWidgetState extends State<FilePreviewAudioWidget>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _player;
  late AnimationController _rotationController;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    );

    _player.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
          // The spinning artwork is decorative: skip it under reduced motion.
          if (state == PlayerState.playing && !AppMotion.isReduced(context)) {
            _rotationController.repeat();
          } else {
            _rotationController.stop();
          }
        });
      }
    });

    _player.onDurationChanged.listen((d) {
      if (mounted) setState(() => _duration = d);
    });

    _player.onPositionChanged.listen((p) {
      if (mounted) setState(() => _position = p);
    });

    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      await _player.setSource(DeviceFileSource(widget.filePath));
    } catch (e) {
      debugPrint('Audio initialization failed: $e');
    }
  }

  @override
  void dispose() {
    _player.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  void _playPause() {
    if (_playerState == PlayerState.playing) {
      _player.pause();
    } else {
      _player.resume();
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final diskColor = theme.colorScheme.surfaceContainerHigh;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _AudioDisc(
              diskColor: diskColor,
              theme: theme,
              rotationController: _rotationController,
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(_position),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
                Text(
                  _formatDuration(_duration),
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.white70),
                ),
              ],
            ),
            Slider(
              activeColor: AppTokens.signalBlue,
              inactiveColor: Colors.white24,
              value: _position.inMilliseconds.toDouble(),
              max: _duration.inMilliseconds.toDouble() > 0
                  ? _duration.inMilliseconds.toDouble()
                  : 1.0,
              onChanged: (value) {
                _player.seek(Duration(milliseconds: value.toInt()));
              },
            ),
            const SizedBox(height: 16),
            AppIconButton(
              size: 72,
              iconSize: 64,
              color: Colors.white,
              backgroundColor: Colors.transparent,
              onTap: _playPause,
              icon: _playerState == PlayerState.playing
                  ? LucideIcons.circle_pause
                  : LucideIcons.circle_play,
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioDisc extends StatelessWidget {
  const _AudioDisc({
    required this.diskColor,
    required this.theme,
    required this.rotationController,
  });

  final Color diskColor;
  final ThemeData theme;
  final AnimationController rotationController;

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: rotationController,
      child: Container(
        width: 180,
        height: 180,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: diskColor,
          border: Border.all(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.1),
            width: 6,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: const Center(
          child: Icon(
            LucideIcons.eighth_notes,
            color: AppTokens.signalBlue,
            size: 72,
          ),
        ),
      ),
    );
  }
}
