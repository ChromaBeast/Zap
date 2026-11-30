import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Zap logo mark followed by the "Zap" wordmark (auth and onboarding headers).
class AuthBrandMark extends StatelessWidget {
  const AuthBrandMark({super.key, this.logoSize = 40, this.color});

  final double logoSize;

  /// Wordmark colour; defaults to primary ink.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Image.asset(
            AssetDirectory.logoTransparent,
            width: logoSize,
            height: logoSize,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          AppCopy.text('uife2079dc'),
          style: AppTokens.titleLg.copyWith(
            color: color ?? AppTokens.textFor(context),
          ),
        ),
      ],
    );
  }
}
