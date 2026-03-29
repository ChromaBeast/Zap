import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';

class ThemeModeTile extends StatelessWidget {
  const ThemeModeTile({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (ctrl) {
        final theme = Theme.of(context);
        final isSuperDark = ctrl.isSuperDark;
        final cardColor = theme.cardColor;
        final textColor = theme.colorScheme.onSurface;
        final subtitleColor = textColor.withValues(alpha: 0.62);
        final iconBg = AppTheme.primaryColor.withValues(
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
                        color: AppTheme.primaryColor,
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
                            'Choose Light, Dark, or Super Dark Mode.',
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
                _ThemeOption(
                  title: 'Light',
                  subtitle: 'Bright surfaces and daytime contrast.',
                  icon: Icons.light_mode_rounded,
                  selected: ctrl.selection == AppThemeSelection.light,
                  onTap: () => ctrl.setSelection(AppThemeSelection.light),
                ),
                const SizedBox(height: 10),
                _ThemeOption(
                  title: 'Dark',
                  subtitle: 'Balanced dark surfaces with clear depth.',
                  icon: Icons.nightlight_round,
                  selected: ctrl.selection == AppThemeSelection.dark,
                  onTap: () => ctrl.setSelection(AppThemeSelection.dark),
                ),
                const SizedBox(height: 10),
                _ThemeOption(
                  title: 'Super Dark Mode',
                  subtitle: 'AMOLED-friendly blacks that cut screen glow.',
                  icon: Icons.dark_mode_rounded,
                  selected: ctrl.selection == AppThemeSelection.superDark,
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

class _ThemeOption extends StatelessWidget {
  const _ThemeOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = titleColor.withValues(alpha: 0.62);
    final backgroundColor = selected
        ? AppTheme.primaryColor.withValues(alpha: 0.12)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.42);
    final borderColor = selected
        ? AppTheme.primaryColor.withValues(alpha: 0.34)
        : theme.dividerColor.withValues(alpha: 0.82);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.primaryColor.withValues(alpha: 0.16)
                        : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    color: selected
                        ? AppTheme.primaryColor
                        : titleColor.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color:
                        selected ? AppTheme.primaryColor : Colors.transparent,
                    border: Border.all(
                      color: selected
                          ? AppTheme.primaryColor
                          : theme.dividerColor.withValues(alpha: 0.9),
                      width: 1.6,
                    ),
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
