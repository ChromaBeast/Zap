import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'ambient_loop.dart';
import 'app_ambient_painter.dart';

/// Screen shell for Zap pages with declarative ambient background rendering.
///
/// Use this for **standalone** screens (profile, settings, scan, etc.).
/// Tab pages inside [MainScreen] should use [AppPageBody] instead to avoid
/// nesting multiple [Scaffold]s.
class AppScaffold extends StatefulWidget {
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

  const AppScaffold({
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
  State<AppScaffold> createState() => _ZapScaffoldState();
}

class _ZapScaffoldState extends State<AppScaffold>
    with SingleTickerProviderStateMixin {
  late final AmbientLoop _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AmbientLoop(this, widget.ambient);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Deferred from initState so the reduced-motion query is legal, and re-run
    // whenever the platform setting changes.
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant AppScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAmbient(modeChanged: oldWidget.ambient != widget.ambient);
  }

  // Reduced motion holds the painter on a single static frame instead of
  // removing the wash entirely.
  void _syncAmbient({bool modeChanged = false}) => _ambient.sync(
        mode: widget.ambient,
        reduced: AppMotion.isReduced(context),
        modeChanged: modeChanged,
      );

  @override
  void dispose() {
    _ambient.dispose();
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
          decoration: BoxDecoration(color: AppTokens.backgroundFor(context)),
        ),
        if (widget.ambient != AmbientMode.none)
          // Isolated so the looping wash repaints alone, not the screen above.
          RepaintBoundary(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambient.controller,
                builder: (context, _) => CustomPaint(
                  painter: AppAmbientPainter(
                    mode: widget.ambient,
                    progress: _ambient.controller.value,
                    isDark: Theme.of(context).brightness == Brightness.dark,
                    baseColor: baseColor,
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: widget.padding ?? const EdgeInsets.all(AppTokens.space16),
          child: widget.body,
        ),
      ],
    );

    if (widget.safeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      extendBody: widget.extendBody,
      backgroundColor: AppTokens.backgroundFor(context),
      appBar: widget.appBar,
      floatingActionButton: widget.floatingActionButton ?? widget.fab,
      bottomNavigationBar: widget.bottomNavigationBar,
      body: content,
    );
  }
}
