import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/shared/state/app_runtime.dart';

class AppearanceSettingsGroup extends ConsumerWidget {
  const AppearanceSettingsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);

    final swatches = [
      (color: const Color(0xFF00D9FF), appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (color: const Color(0xFF7F00FF), appColor: AppColor.indigo, label: 'Circuit'),
      (color: const Color(0xFF9C27B0), appColor: AppColor.indigo, label: 'Royal'),
      (color: const Color(0xFFFF0080), appColor: AppColor.violet, label: 'Afterburn'),
      (color: const Color(0xFFFF5722), appColor: AppColor.violet, label: 'Orange'),
    ];

    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Mode',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.getTextPrimary(context)),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSignalBuilder(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: AppThemeSelection.values.map((selection) {
                  final isSelected = ctrl.selection == selection;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ZapChip(
                      label: selection.label,
                      isSelected: isSelected,
                      onTap: () => ctrl.setSelection(selection),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Accent Color',
            style: AppTextStyles.titleMedium.copyWith(color: AppColors.getTextPrimary(context)),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppSignalBuilder(() {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: swatches.map((swatch) {
                final isSelected = ctrl.appColor == swatch.appColor &&
                    ctrl.primaryColor == swatch.color;

                return GestureDetector(
                  onTap: () => ctrl.setAppColor(swatch.appColor),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: swatch.color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? AppColors.getTextPrimary(context) : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: swatch.color.withValues(alpha: 0.3),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          ZapListTile(
            leading: Icon(Icons.language_rounded, color: AppColors.primary),
            title: 'Language',
            subtitle: 'Preferred language',
            trailing: AppSignalBuilder(() {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: localeService.locale.value.languageCode,
                  dropdownColor: AppColors.getSurface(context),
                  items: const [
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                  ],
                  onChanged: (lang) {
                    if (lang != null) {
                      localeService.setLocale(Locale(lang));
                    }
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
