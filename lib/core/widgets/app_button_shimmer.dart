part of 'app_button.dart';

class _ButtonShimmer extends StatefulWidget {
  const _ButtonShimmer({required this.color});

  final Color color;

  @override
  State<_ButtonShimmer> createState() => _ButtonShimmerState();
}

class _ButtonShimmerState extends State<_ButtonShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.glacial,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('loading'),
      width: 88,
      height: 6,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.rFull),
              gradient: LinearGradient(
                begin: Alignment(-1 + (_controller.value * 2), 0),
                end: Alignment(1 + (_controller.value * 2), 0),
                colors: [
                  widget.color.withValues(alpha: 0.18),
                  widget.color.withValues(alpha: 0.92),
                  widget.color.withValues(alpha: 0.18),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
