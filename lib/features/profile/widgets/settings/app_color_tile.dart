import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_color.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/features/profile/widgets/settings/settings_choice_tile.dart';

class AppColorTile extends StatelessWidget {
  const AppColorTile({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (ctrl) {
        final theme = Theme.of(context);
        final isSuperDark = ctrl.isSuperDark;
        final cardColor = theme.cardColor;
        final textColor = theme.colorScheme.onSurface;
        final subtitleColor = textColor.withValues(alpha: 0.62);
        final accent = ctrl.primaryColor;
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
                      child: Icon(
                        Icons.color_lens_outlined,
                        color: accent,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Primary Color',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Choose the accent color used across buttons, highlights, and links.',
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
                for (final appColor in AppColor.values) ...[
                  SettingsChoiceTile(
                    title: appColor.label,
                    subtitle: appColor.description,
                    icon: Icons.palette_rounded,
                    selected: ctrl.appColor == appColor,
                    accentColor: appColor.primaryColor,
                    onTap: () => ctrl.setAppColor(appColor),
                  ),
                  if (appColor != AppColor.values.last)
                    const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
