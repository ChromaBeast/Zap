import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_brand_panel.dart';
import 'package:zap/features/auth/widgets/auth_header.dart';
import 'package:zap/features/auth/widgets/auth_legal_footer.dart';

/// Page shell for every auth screen.
///
/// Phones and narrow windows get a single 24px-padded column with the legal
/// note pinned to the bottom. Wide windows split 50/50: a deep-blue brand
/// panel on the left and the form, vertically centred, on the right.
class AuthShell extends StatefulWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showLegalFooter;
  final bool showBrand;
  final Object? transitionKey;

  /// Replaces the brand row, e.g. with an [AuthBackLink].
  final Widget? leading;
  final IconData? heroIcon;
  final Color? heroTone;

  /// Centres the header and content (status screens such as the update gate).
  final bool centered;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showLegalFooter = true,
    this.showBrand = true,
    this.transitionKey,
    this.leading,
    this.heroIcon,
    this.heroTone,
    this.centered = false,
  });

  /// Window width from which the brand panel appears.
  static const double splitBreakpoint = 1024;

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: AppMotion.normal,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: AppMotion.ease,
    );
    _entranceController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.isReduced(context)) {
      _entranceController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final split = MediaQuery.sizeOf(context).width >= AuthShell.splitBreakpoint;
    final formSide = SafeArea(
      left: !split,
      child: _FormColumn(
        shell: widget,
        split: split,
        opacity: _fadeAnimation,
      ),
    );

    return Scaffold(
      backgroundColor: AppTokens.backgroundFor(context),
      resizeToAvoidBottomInset: true,
      body: split
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(child: AuthBrandPanel()),
                Expanded(child: formSide),
              ],
            )
          : formSide,
    );
  }
}

class _FormColumn extends StatelessWidget {
  const _FormColumn({
    required this.shell,
    required this.split,
    required this.opacity,
  });

  final AuthShell shell;
  final bool split;
  final Animation<double> opacity;

  @override
  Widget build(BuildContext context) {
    const vertical = AppTokens.space16;
    final horizontal = split ? AppTokens.space48 : AppTokens.space24;
    // Short phones (e.g. 320x640 at large text) need tighter gaps so the
    // submit and footer actions stay on screen.
    final compact = MediaQuery.sizeOf(context).height < 720;
    final sectionGap = compact ? AppTokens.space20 : AppTokens.space32;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthHeader(
          title: shell.title,
          subtitle: shell.subtitle,
          // The brand panel already carries the logo on wide windows.
          showBrand: shell.showBrand && !split,
          leading: shell.leading,
          heroIcon: shell.heroIcon,
          heroTone: shell.heroTone,
          centered: shell.centered,
        ),
        SizedBox(height: sectionGap),
        shell.form,
        if (shell.footer != null) ...[
          const SizedBox(height: AppTokens.space24),
          shell.footer!,
        ],
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: horizontal,
          vertical: vertical,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: split ? 400 : 440,
              minHeight: (constraints.maxHeight - vertical * 2)
                  .clamp(0.0, double.infinity),
            ),
            child: FadeTransition(
              opacity: opacity,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (split || shell.centered)
                    const SizedBox(height: AppTokens.space16),
                  Padding(
                    padding: EdgeInsets.only(bottom: sectionGap),
                    child: content,
                  ),
                  if (shell.showLegalFooter)
                    const AuthLegalFooter()
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
