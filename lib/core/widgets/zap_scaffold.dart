import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'zap_ambient_painter.dart';

/// Screen shell for Zap pages with declarative ambient background rendering.
///
/// Use this for **standalone** screens (profile, settings, scan, etc.).
/// Tab pages inside [MainScreen] should use [ZapPageBody] instead to avoid
/// nesting multiple [Scaffold]s.
class ZapScaffold extends StatefulWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final Widget? fab;
  final Widget? bottomNavigationBar;
  final EdgeInsetsGeometry? padding;
  final bool extendBody;
  final bool safeArea;
  final AmbientMode ambient;
  final Color? ambientColor;
  final bool dynamicColor;

  const ZapScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.fab,
    this.bottomNavigationBar,
    this.padding,
    this.extendBody = false,
    this.safeArea = true,
    this.ambient = AmbientMode.breathe,
    this.ambientColor,
    this.dynamicColor = false,
  });

  @override
  State<ZapScaffold> createState() => _ZapScaffoldState();
}

class _ZapScaffoldState extends State<ZapScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambientController;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8),
    );
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant ZapScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ambient != widget.ambient) {
      _ambientController.duration = widget.ambient == AmbientMode.pulse
          ? const Duration(seconds: 2)
          : const Duration(seconds: 8);
    }
    _syncAmbient();
  }

  void _syncAmbient() {
    if (widget.ambient == AmbientMode.none) {
      _ambientController.stop();
      return;
    }
    if (!_ambientController.isAnimating) {
      _ambientController.repeat(reverse: widget.ambient == AmbientMode.pulse);
    }
  }

  @override
  void dispose() {
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = widget.ambientColor ??
        (widget.dynamicColor
            ? Theme.of(context).colorScheme.secondary
            : Theme.of(context).colorScheme.primary);

    Widget content = Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: ZapTokens.backgroundFor(context)),
        ),
        if (widget.ambient != AmbientMode.none)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (context, _) => CustomPaint(
                painter: ZapAmbientPainter(
                  mode: widget.ambient,
                  progress: _ambientController.value,
                  isDark: Theme.of(context).brightness == Brightness.dark,
                  baseColor: baseColor,
                ),
              ),
            ),
          ),
        Padding(
          padding: widget.padding ?? const EdgeInsets.all(ZapTokens.space16),
          child: widget.body,
        ),
      ],
    );

    if (widget.safeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      extendBody: widget.extendBody,
      backgroundColor: ZapTokens.backgroundFor(context),
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton ?? widget.fab,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: content,
    );
  }
}
