import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'ambient_loop.dart';
import 'app_ambient_painter.dart';

/// Lightweight ambient-background container for tab pages embedded inside
/// a parent [Scaffold] (e.g. [MainScreen]).
///
/// Unlike [AppScaffold], this does **not** create its own [Scaffold], avoiding
/// the nested-scaffold sizing bug.  Use this for every tab body inside the
/// main navigation shell.
class AppPageBody extends StatefulWidget {
  final Widget child;
  final AmbientMode ambient;
  final Color? ambientColor;
  final EdgeInsetsGeometry padding;
  final bool useSafeArea;

  const AppPageBody({
    super.key,
    required this.child,
    this.ambient = AmbientMode.breathe,
    this.ambientColor,
    this.padding = EdgeInsets.zero,
    this.useSafeArea = true,
  });

  @override
  State<AppPageBody> createState() => _ZapPageBodyState();
}

class _ZapPageBodyState extends State<AppPageBody>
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
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant AppPageBody old) {
    super.didUpdateWidget(old);
    _syncAmbient(modeChanged: old.ambient != widget.ambient);
  }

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
    final baseColor =
        widget.ambientColor ?? Theme.of(context).colorScheme.primary;

    Widget body = Padding(padding: widget.padding, child: widget.child);
    if (widget.useSafeArea) body = SafeArea(child: body);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (widget.ambient != AmbientMode.none)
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
        body,
      ],
    );
  }
}
