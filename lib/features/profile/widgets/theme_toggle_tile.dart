import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';

/// A settings tile that toggles between light and dark theme.
/// Reads [ThemeController.isDark] and calls [ThemeController.toggle].
class ThemeToggleTile extends StatelessWidget {
  const ThemeToggleTile({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (ctrl) {
        final isDark = ctrl.isDark;
        final cardColor = Theme.of(context).cardColor;
        final textColor = Theme.of(context).colorScheme.onSurface;
        final subtitleColor =
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
        final iconBg =
            AppTheme.primaryColor.withValues(alpha: isDark ? 0.22 : 0.1);

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: SwitchListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            secondary: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isDark ? Icons.dark_mode : Icons.light_mode,
                color: AppTheme.primaryColor,
              ),
            ),
            title: Text(
              'Dark Mode',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            subtitle: Text(
              'Toggle app theme',
              style: TextStyle(color: subtitleColor, fontSize: 12),
            ),
            value: isDark,
            onChanged: (_) => ctrl.toggle(),
            activeThumbColor: AppTheme.primaryColor,
          ),
        );
      },
    );
  }
}
