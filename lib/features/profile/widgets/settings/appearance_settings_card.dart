import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';

class AppearanceSettingsCard extends ConsumerWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final locale = ref.watch(localeServiceProvider);
    final activeLangName =
        locale.locale.value.languageCode == 'hi' ? 'हिंदी' : 'English';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppSettingsTile(
            icon: ctrl.isSuperDark
                ? Icons.brightness_2_rounded
                : (ctrl.isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded),
            title: AppCopy.text('ui4eaf7c92'),
            subtitle: ctrl.selection.label,
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => ThemePickerSheet.show(context),
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: Icons.language_rounded,
            title: AppCopy.text('ui9a73db9b'),
            subtitle: AppCopy.text('uid238c97c', [(activeLangName).toString()]),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => LanguagePickerSheet.show(context),
          ),
        ],
      ),
    );
  }
}
