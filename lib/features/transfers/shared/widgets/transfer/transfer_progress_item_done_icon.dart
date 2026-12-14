part of 'transfer_progress_item.dart';

/// Length of the finish moment: inside the 300ms ceiling for one-off motion.
const Duration _finishDuration = Duration(milliseconds: 300);

/// The card's file icon, which turns into a success check when the transfer
/// finishes while the card is on screen.
///
/// Peak-end rule: the finish is the part people remember, so it gets its own
/// moment instead of a pill quietly changing to "Done". The check pops past
/// full size and settles back (follow-through) while a ring breaks out behind
/// it (secondary action). The whole moment takes [_finishDuration]. Under
/// reduced motion the icon only cross-fades. A card that is first built
/// already finished shows the check at rest, with no celebration.
class _TransferProgressStatusIcon extends StatefulWidget {
  const _TransferProgressStatusIcon({
    required this.fileName,
    required this.accentColor,
    required this.completed,
  });

  final String fileName;
  final Color accentColor;
  final bool completed;

  /// Tile edge, matching the card header's other 48dp leading elements.
  static const double size = 48;

  @override
  State<_TransferProgressStatusIcon> createState() =>
      _TransferProgressStatusIconState();
}

class _TransferProgressStatusIconState
    extends State<_TransferProgressStatusIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _finishDuration,
    value: widget.completed ? 1 : 0,
  );

  /// Overshoot to 112% by 60% of the way, then settle at full size.
  static final Animatable<double> _pop = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.6, end: 1.12)
          .chain(CurveTween(curve: AppMotion.emphasizedOut)),
      weight: 60,
    ),
    TweenSequenceItem(
      tween: Tween(begin: 1.12, end: 1.0)
          .chain(CurveTween(curve: AppMotion.easeInOut)),
      weight: 40,
    ),
  ]);

  /// Only a finish seen live celebrates; one already done when built does not.
  bool _celebrating = false;

  @override
  void didUpdateWidget(covariant _TransferProgressStatusIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.completed == oldWidget.completed) return;
    if (widget.completed) {
      _celebrating = true;
      _controller.forward(from: 0);
    } else {
      // A retried transfer goes back to its file icon at once.
      _celebrating = false;
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final success = AppTokens.successFor(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        final fade = const Interval(0, 0.4).transform(t);
        final moving = _celebrating && !reduced;
        return SizedBox.square(
          dimension: _TransferProgressStatusIcon.size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (moving && t < 1) _burst(success, t),
              if (fade < 1)
                Opacity(
                  opacity: 1 - fade,
                  child: _TransferProgressItemIcon(
                    fileName: widget.fileName,
                    accentColor: widget.accentColor,
                    size: _TransferProgressStatusIcon.size,
                  ),
                ),
              if (fade > 0)
                Opacity(
                  opacity: fade,
                  child: Transform.scale(
                    scale: moving ? _pop.transform(t) : 1,
                    child: _doneTile(context, success),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  /// A ring that grows to 1.5x the tile and fades out.
  Widget _burst(Color color, double t) {
    final eased = AppMotion.emphasizedOut.transform(t);
    return IgnorePointer(
      child: Transform.scale(
        scale: 1 + 0.5 * eased,
        child: Container(
          width: _TransferProgressStatusIcon.size,
          height: _TransferProgressStatusIcon.size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.r12),
            border: Border.all(
              color: color.withValues(alpha: 0.5 * (1 - eased)),
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _doneTile(BuildContext context, Color success) {
    return Container(
      width: _TransferProgressStatusIcon.size,
      height: _TransferProgressStatusIcon.size,
      decoration: BoxDecoration(
        color: success.withValues(
            alpha: AppTokens.isDark(context) ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.check,
        size: _TransferProgressStatusIcon.size * 0.5,
        color: success,
      ),
    );
  }
}
