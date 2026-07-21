import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';

class AppearanceSettingsCard extends ConsumerWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);

    final currentLang = localeService.locale.value.languageCode;
    final activeLangName = currentLang == 'hi' ? 'Hindi' : 'English';
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppGlassCard(
      blur: 20,
      opacity: isDark ? 0.45 : 0.65,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppSettingsTile(
            icon: ctrl.isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            title: 'Dark Mode',
            subtitle: ctrl.selection.label,
            trailing: Switch(
              value: ctrl.isDark,
              thumbIcon: const WidgetStateProperty<Icon?>.fromMap({
                WidgetState.selected: Icon(Icons.dark_mode_rounded),
                WidgetState.any: Icon(Icons.light_mode_rounded),
              }),
              onChanged: (val) => ctrl.setSelection(
                val ? AppThemeSelection.dark : AppThemeSelection.light,
              ),
            ),
          ),
          const _HairlineDivider(),
          AppSettingsTile(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: 'Current: $activeLangName',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => LanguagePickerSheet.show(context),
          ),
        ],
      ),
    );
  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      color: AppTokens.inkTertiary.withValues(alpha: 0.2),
    );
  }
}
