import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/profile/widgets/settings/settings_choice_tile.dart';

class ThemeModeTile extends ConsumerWidget {
  const ThemeModeTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    return ListenableBuilder(
      listenable: ctrl,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isSuperDark = ctrl.isSuperDark;
        final cardColor = theme.cardColor;
        final textColor = theme.colorScheme.onSurface;
        final subtitleColor = textColor.withValues(alpha: 0.62);
        final accent = AppTheme.primaryColor;
        final iconBg = accent.withValues(
          alpha: isSuperDark
              ? 0.24
              : ctrl.isDark
                  ? 0.18
                  : 0.1,
        );

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSuperDark
                ? const []
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.palette_outlined,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Theme',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose the Zap atmosphere for demos, focus, or long sessions.',
                            style: TextStyle(
                              color: subtitleColor,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SettingsChoiceTile(
                  title: AppThemeSelection.light.label,
                  subtitle: 'Bright glassy surfaces with cyan highlights.',
                  icon: Icons.light_mode_rounded,
                  selected: ctrl.selection == AppThemeSelection.light,
                  accentColor: accent,
                  onTap: () => ctrl.setSelection(AppThemeSelection.light),
                ),
                const SizedBox(height: 10),
                SettingsChoiceTile(
                  title: AppThemeSelection.dark.label,
                  subtitle: 'Balanced midnight surfaces for the core Zap look.',
                  icon: Icons.nightlight_round,
                  selected: ctrl.selection == AppThemeSelection.dark,
                  accentColor: accent,
                  onTap: () => ctrl.setSelection(AppThemeSelection.dark),
                ),
                const SizedBox(height: 10),
                SettingsChoiceTile(
                  title: AppThemeSelection.superDark.label,
                  subtitle:
                      'An AMOLED-heavy mode with deeper blacks and sharper glow.',
                  icon: Icons.dark_mode_rounded,
                  selected: ctrl.selection == AppThemeSelection.superDark,
                  accentColor: accent,
                  onTap: () => ctrl.setSelection(AppThemeSelection.superDark),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
