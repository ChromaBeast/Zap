import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

/// Pill segmented control (Auto / Nearby / Internet): a sunken track with a
/// single accent-tinted thumb that slides under the selected option.
class TransferModeSwitch extends StatelessWidget {
  const TransferModeSwitch({
    super.key,
    required this.mode,
    required this.onChanged,
  });

  final TransferSendMode mode;
  final ValueChanged<TransferSendMode> onChanged;

  static const double _height = 48;
  static const double _inset = 4;

  static IconData _iconFor(TransferSendMode value) => switch (value) {
        TransferSendMode.auto => LucideIcons.zap,
        TransferSendMode.local => LucideIcons.wifi,
        TransferSendMode.remote => LucideIcons.globe,
      };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final values = TransferSendMode.values;
    final index = values.indexOf(mode);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final duration = reduceMotion ? Duration.zero : AppMotion.slow;
    // -1..1 horizontal alignment for the thumb across N equal slots.
    final alignX =
        values.length == 1 ? 0.0 : -1 + 2 * index / (values.length - 1);

    return Container(
      height: _height,
      padding: const EdgeInsets.all(_inset),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Stack(fit: StackFit.expand, children: [
        AnimatedAlign(
          alignment: Alignment(alignX, 0),
          duration: duration,
          curve: AppMotion.emphasizedOut,
          child: FractionallySizedBox(
            widthFactor: 1 / values.length,
            heightFactor: 1,
            child: _Thumb(color: AppTokens.accentFor(context)),
          ),
        ),
        Row(children: [
          for (final value in values)
            Expanded(child: _option(context, value, duration)),
        ]),
      ]),
    );
  }

  Widget _option(
      BuildContext context, TransferSendMode value, Duration duration) {
    final selected = value == mode;
    final color = selected
        ? AppTokens.accentFor(context)
        : AppTokens.mutedTextFor(context);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        type: MaterialType.transparency,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: selected ? null : () => onChanged(value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: color),
                  duration: duration,
                  builder: (_, c, __) =>
                      Icon(_iconFor(value), size: 18, color: c),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: duration,
                    style: AppTokens.bodyMd.copyWith(
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? AppTokens.textFor(context) : color,
                    ),
                    child: Text(
                      value.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Raised, accent-tinted pill behind the selected option.
class _Thumb extends StatelessWidget {
  const _Thumb({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Lift the thumb above the sunken track in both brightnesses.
    final base = AppTokens.isDark(context)
        ? scheme.surfaceBright
        : scheme.surfaceContainerLowest;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color.alphaBlend(color.withValues(alpha: 0.12), base),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
        border: Border.all(color: color.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 6,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}
