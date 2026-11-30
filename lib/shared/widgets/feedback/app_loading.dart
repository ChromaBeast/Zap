import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/utils/asset_directory.dart';

class AppLoading extends StatefulWidget {
  final String? message;
  final bool isFullScreen;

  const AppLoading({
    super.key,
    this.message,
    this.isFullScreen = false,
  });

  @override
  State<AppLoading> createState() => _AppLoadingState();
}

class _AppLoadingState extends State<AppLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 2));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reduced motion: show the logo still instead of spinning.
    AppMotion.loopUnlessReduced(context, _controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final column = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        RotationTransition(
          turns: _controller,
          child: ExcludeSemantics(
            child: Image.asset(
              AssetDirectory.logoTransparent,
              width: 42,
              height: 42,
            ),
          ),
        ),
        if (widget.message != null) ...[
          const SizedBox(height: 16),
          Text(
            widget.message!,
            style: TextStyle(
              // Muted token keeps readable contrast on the dark splash.
              color: AppTokens.mutedTextFor(context),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );

    // Announce the busy state once; the message (if any) is read as the label.
    final loader = Semantics(
      liveRegion: true,
      label: widget.message ?? AppCopy.text('uic4e2f181'),
      excludeSemantics: true,
      child: column,
    );

    if (widget.isFullScreen) {
      return Scaffold(
        body: Center(child: loader),
      );
    }

    return Center(child: loader);
  }
}
