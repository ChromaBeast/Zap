import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_color.dart';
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

    final swatches = [
      (color: AppTokens.signalBlue, appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (color: AppTokens.signalPurple, appColor: AppColor.indigo, label: 'Circuit'),
      (color: const Color(0xFF9C27B0), appColor: AppColor.indigo, label: 'Royal'),
      (color: AppTokens.signalRose, appColor: AppColor.violet, label: 'Afterburn'),
      (color: AppTokens.signalAmber, appColor: AppColor.violet, label: 'Orange'),
    ];

    final box = GetStorage();
    final activeSwatchIndex = box.read<int>('zap_accent_color_index') ?? 0;
    final swatchIndex = activeSwatchIndex.clamp(0, swatches.length - 1);
    final activeSwatch = swatches[swatchIndex];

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
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
            ),
            child: AppDropdown<AppThemeSelection>(
              label: 'Theme Mode',
              value: ctrl.selection,
              items: AppThemeSelection.values.map((selection) {
                return DropdownMenuItem(
                  value: selection,
                  child: Text(selection.label),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) ctrl.setSelection(val);
              },
            ),
          ),
          const _HairlineDivider(),
          AppSettingsTile(
            icon: Icons.color_lens_outlined,
            title: 'Accent Color',
            subtitle: 'Current: ${activeSwatch.label}',
            trailing: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: activeSwatch.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
            ),
            onTap: () => AccentColorPickerSheet.show(context),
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
