import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/core/widgets/app_chip.dart';
import 'package:zap/core/widgets/app_list_tile.dart';
import 'package:zap/shared/state/app_runtime.dart';

class AppearanceSettingsGroup extends ConsumerWidget {
  const AppearanceSettingsGroup({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final localeService = ref.watch(localeServiceProvider);

    final swatches = [
      (color: AppTokens.signalBlue, appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (
        color: AppTokens.signalPurple,
        appColor: AppColor.indigo,
        label: 'Circuit'
      ),
      (
        color: const Color(0xFF9C27B0),
        appColor: AppColor.indigo,
        label: 'Royal'
      ),
      (
        color: AppTokens.signalRose,
        appColor: AppColor.violet,
        label: 'Afterburn'
      ),
      (
        color: AppTokens.signalAmber,
        appColor: AppColor.violet,
        label: 'Orange'
      ),
    ];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Mode',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space8),
          AppSignalBuilder(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: AppThemeSelection.values.map((selection) {
                  final isSelected = ctrl.selection == selection;
                  return Padding(
                    padding: const EdgeInsets.only(right: AppTokens.space8),
                    child: AppChip(
                      label: selection.label,
                      isSelected: isSelected,
                      onTap: () => ctrl.setSelection(selection),
                    ),
                  );
                }).toList(),
              ),
            );
          }),
          const SizedBox(height: AppTokens.space16),
          Text(
            'Accent Color',
            style: AppTokens.titleMd.copyWith(
              color: AppTokens.textFor(context),
            ),
          ),
          const SizedBox(height: AppTokens.space8),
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
                        color: isSelected
                            ? AppTokens.textFor(context)
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: AppTokens.glow(swatch.color, 12),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: AppTokens.space16),
          AppListTile(
            leading:
                const Icon(Icons.language_rounded, color: AppTokens.signalBlue),
            title: 'Language',
            subtitle: 'Preferred language',
            trailing: AppSignalBuilder(() {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: localeService.locale.value.languageCode,
                  dropdownColor: AppTokens.cardFor(context),
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.textFor(context),
                  ),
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
