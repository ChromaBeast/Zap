import 'package:material_ui/material_ui.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Smallest tap area, from the Material and Android accessibility guidance.
const double _minTapTarget = 48;

/// Circular icon button with optional badge powered by expressive motion and haptics.
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final int badgeCount;
  final bool showBadgeDot;
  final double size;
  final bool glow;
  final Color? color;
  final Color? backgroundColor;
  final double? iconSize;
  final String? semanticLabel;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.semanticLabel,
    this.badgeCount = 0,
    this.showBadgeDot = false,
    this.size = 48,
    this.glow = false,
    this.color,
    this.backgroundColor,
    this.iconSize,
  });

  @override
  State<AppIconButton> createState() => _ZapIconButtonState();
}

class _ZapIconButtonState extends State<AppIconButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    if (value) {
      M3EHaptics.trigger(M3EHapticFeedback.light);
    }
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final button = _IconButtonFace(
      setPressed: _setPressed,
      onTap: widget.onTap,
      pressed: _pressed,
      size: widget.size,
      backgroundColor: widget.backgroundColor,
      glow: widget.glow,
      icon: widget.icon,
      iconSize: widget.iconSize,
      color: widget.color,
    );

    final showBadge = widget.showBadgeDot || widget.badgeCount > 0;
    Widget result = showBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              button,
              PositionedDirectional(
                end: 0,
                top: 0,
                child: _IconButtonBadge(
                  badgeCount: widget.badgeCount,
                ),
              ),
            ],
          )
        : button;

    final effectiveLabel = widget.semanticLabel ?? widget.tooltip;
    result = Semantics(
      label: effectiveLabel,
      button: true,
      enabled: widget.onTap != null,
      child: result,
    );

    if (widget.tooltip != null) {
      result = Tooltip(message: widget.tooltip!, child: result);
    }

    return result;
  }
}

class _IconButtonBadge extends StatelessWidget {
  const _IconButtonBadge({
    required this.badgeCount,
  });

  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 10, minHeight: 10),
      padding: badgeCount > 0
          ? const EdgeInsets.symmetric(horizontal: 4)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppTokens.dangerFor(context),
        shape: BoxShape.circle,
      ),
      child: badgeCount > 0
          ? Center(
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onError,
                  fontSize: 12,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
    );
  }
}

class _IconButtonFace extends StatelessWidget {
  const _IconButtonFace({
    required this.setPressed,
    required this.onTap,
    required this.pressed,
    required this.size,
    required this.backgroundColor,
    required this.glow,
    required this.icon,
    required this.iconSize,
    required this.color,
  });

  final void Function(bool) setPressed;
  final void Function()? onTap;
  final bool pressed;
  final double size;
  final Color? backgroundColor;
  final bool glow;
  final IconData icon;
  final double? iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setPressed(true),
      onTapUp: (_) => setPressed(false),
      onTapCancel: () => setPressed(false),
      onTap: onTap,
      // Fitts's law: a smaller circle still gets a full 48dp tap area, so the
      // target you have to hit never shrinks with the icon.
      child: SizedBox.square(
        dimension: size < _minTapTarget ? _minTapTarget : size,
        child: Center(child: _scaledCircle(context)),
      ),
    );
  }

  Widget _scaledCircle(BuildContext context) {
    return AnimatedScale(
      scale: pressed ? 0.92 : 1,
      duration: M3EMotion.short3,
      curve: AppMotion.spring,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ??
              AppTokens.elevatedFor(context).withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: glow
              ? AppTokens.glow(Theme.of(context).colorScheme.primary, 18)
              : const <BoxShadow>[],
        ),
        child: Icon(
          icon,
          size: iconSize ?? 20,
          color: color ?? AppTokens.textFor(context),
        ),
      ),
    );
  }
}
