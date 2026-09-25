import 'package:flutter/material.dart';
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
    final radius = BorderRadius.circular(
      widget.borderRadius ??
          (widget.elevated ? M3EShapes.largeIncreased : M3EShapes.large),
    );
    final fill = widget.color ??
        (widget.elevated
            ? AppTokens.elevatedFor(context)
            : AppTokens.cardFor(context));
    final shadow = widget.elevated ? AppTokens.shadowMd : AppTokens.shadowSm;

    Widget surface({required bool pressed, required bool focused}) {
      final showBorder = focused || widget.borderColor != null;
      return AnimatedScale(
        scale: pressed ? 0.97 : 1,
        curve: AppMotion.spring,
        duration: M3EMotion.short3,
        child: AnimatedContainer(
          duration: M3EMotion.short4,
          curve: M3EMotion.standard,
          clipBehavior: widget.clipBehavior,
          padding: widget.padding ?? const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            border: showBorder
                ? Border.all(
                    color: focused
                        ? AppTokens.signalBlue.withValues(alpha: 0.7)
                        : widget.borderColor!,
                  )
                : null,
            boxShadow: [
              ...shadow,
              if (widget.glow != null)
                BoxShadow(
                  color: widget.glow!.withValues(alpha: 0.20),
                  blurRadius: 34,
                  spreadRadius: -2,
                ),
            ],
            gradient: widget.glow == null
                ? null
                : RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 1.2,
                    colors: [
                      widget.glow!.withValues(alpha: 0.16),
                      fill,
                    ],
                  ),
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
            return surface(pressed: pressed, focused: focused);
          },
        ),
      ),
    );
  }
}
