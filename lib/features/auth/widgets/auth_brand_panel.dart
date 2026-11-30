import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Deep-blue brand half of the desktop auth layout.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final body = Colors.white.withValues(alpha: 0.88);
    return ColoredBox(
      key: const ValueKey('auth-brand-panel'),
      color: AppTokens.primaryDark,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.all(AppTokens.space64),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppTokens.space64 * 2)
                  .clamp(0.0, double.infinity),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppTokens.r12),
                      ),
                      child: Image.asset(AssetDirectory.logoTransparent),
                    ),
                    const SizedBox(width: AppTokens.space12),
                    Text(
                      AppCopy.text('uife2079dc'),
                      style: AppTokens.displayMd.copyWith(color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.space48),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppCopy.text('ui8da5a8b1'),
                      style: AppTokens.hero.copyWith(
                        color: Colors.white,
                        height: 1.1,
                        letterSpacing: AppTokens.trackingTight,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Text(
                      AppCopy.text('ui8dca926a'),
                      style: AppTokens.body.copyWith(color: body),
                    ),
                    const SizedBox(height: AppTokens.space24),
                    Wrap(
                      spacing: AppTokens.space8,
                      runSpacing: AppTokens.space8,
                      children: [
                        _chip(LucideIcons.shield_check, 'uia7f835fc'),
                        _chip(LucideIcons.hard_drive, 'ui8cd313dd'),
                        _chip(LucideIcons.wifi_off, 'uibc3af3b2'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String key) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 6),
          Text(
            AppCopy.text(key),
            style: AppTokens.bodyMd.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
