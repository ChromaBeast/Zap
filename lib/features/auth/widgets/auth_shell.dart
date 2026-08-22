import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/widgets/auth_card.dart';
import 'package:zap/features/auth/widgets/auth_legal_footer.dart';
import 'package:zap/features/auth/widgets/auth_shell_wordmark.dart';

/// Shared frame for every auth screen: ambient background, centred scroll area,
/// and a staggered entrance running wordmark -> card -> legal line.
///
/// The stagger replaces a single hand-rolled 500ms fade-and-slide over the whole
/// column. Delays sit in the 60ms band, so the sequence reads as one arrival
/// rather than three separate ones, and nothing waits on it to become tappable.
class AuthShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget form;
  final Widget? footer;
  final bool showLegalFooter;

  /// Forwarded to [AuthCard]. Change it to cross-fade the card's whole contents
  /// when a screen replaces its own state in place.
  final Object? transitionKey;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.form,
    this.footer,
    this.showLegalFooter = true,
    this.transitionKey,
  });

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      ambient: AmbientMode.breathe,
      padding: EdgeInsets.zero,
      safeArea: false,
      body: Container(
        alignment: Alignment.center,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space20,
            vertical: AppTokens.space40,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppEntranceStagger(child: ZapWordmark()),
                const SizedBox(height: AppTokens.space32),
                AppEntranceStagger(
                  delay: const Duration(milliseconds: 60),
                  child: AuthCard(
                    title: title,
                    subtitle: subtitle,
                    form: form,
                    footer: footer,
                    transitionKey: transitionKey,
                  ),
                ),
                if (showLegalFooter)
                  const AppEntranceStagger(
                    delay: Duration(milliseconds: 120),
                    child: AuthLegalFooter(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
