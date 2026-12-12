import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double? borderRadius;
  final Color? glow;
  final bool elevated;
  final String? semanticLabel;
  final Clip clipBehavior;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius,
    this.glow,
    this.elevated = false,
    this.semanticLabel,
    this.clipBehavior = Clip.none,
  });

  @override
  State<AppCard> createState() => _ZapCardState();
}

class _ZapCardState extends State<AppCard> {
  @override
  Widget build(BuildContext context) {
    // Design system card: 20 radius, soft neutral fill, no resting outline.
    // Elevated cards (sheets/popovers) sit on the elevated surface with a
    // soft shadow. A `glow` is rendered as an accent-tinted border, not a halo.
    // The resting border stays 1px but transparent, so the card keeps the
    // same size it had with the old hairline.
    final radius = BorderRadius.circular(widget.borderRadius ?? AppTokens.r20);
    final fill = widget.color ??
        (widget.elevated
            ? AppTokens.elevatedSurfaceFor(context)
            : AppTokens.cardFor(context));
    final shadow = widget.elevated ? AppTokens.shadowSm : const <BoxShadow>[];
    final restingBorder = widget.borderColor ??
        (widget.glow?.withValues(alpha: 0.45) ?? Colors.transparent);

    Widget surface({
      required bool pressed,
      required bool focused,
      bool hovered = false,
    }) {
      final hoverFill = hovered
          ? Color.alphaBlend(
              (AppTokens.isDark(context) ? Colors.white : Colors.black)
                  .withValues(alpha: 0.04),
              fill)
          : fill;
      return AnimatedScale(
        scale: pressed ? 0.98 : 1,
        curve: AppMotion.spring,
        duration: M3EMotion.short3,
        child: AnimatedContainer(
          duration: M3EMotion.short4,
          curve: M3EMotion.standard,
          clipBehavior: widget.clipBehavior,
          padding: widget.padding ?? const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            color: hoverFill,
            borderRadius: radius,
            border: Border.all(
              color: focused ? AppTokens.signalBlue : restingBorder,
              width: focused ? 2 : 1,
            ),
            boxShadow: shadow,
          ),
          child: widget.child,
        ),
      );
    }

    if (widget.onTap == null) {
      return Padding(
        padding: widget.margin ?? EdgeInsets.zero,
        child: surface(pressed: false, focused: false),
      );
    }

    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: Semantics(
        button: true,
        label: widget.semanticLabel,
        child: AppPressable(
          onTap: widget.onTap,
          builder: (context,
              {required hovered, required pressed, required focused}) {
            return surface(
                pressed: pressed, focused: focused, hovered: hovered);
          },
        ),
      ),
    );
  }
}
