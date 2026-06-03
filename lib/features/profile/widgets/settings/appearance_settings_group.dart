import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
      (color: ZapTokens.signalBlue, appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (
        color: ZapTokens.signalPurple,
        appColor: AppColor.indigo,
        label: 'Circuit'
      ),
      (
        color: const Color(0xFF9C27B0),
        appColor: AppColor.indigo,
        label: 'Royal'
      ),
      (
        color: ZapTokens.signalRose,
        appColor: AppColor.violet,
        label: 'Afterburn'
      ),
      (
        color: ZapTokens.signalAmber,
        appColor: AppColor.violet,
        label: 'Orange'
      ),
    ];

    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Theme Mode',
            style: ZapTokens.titleMd.copyWith(
              color: ZapTokens.textFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space8),
          AppSignalBuilder(() {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: AppThemeSelection.values.map((selection) {
                  final isSelected = ctrl.selection == selection;
                  return Padding(
                    padding: const EdgeInsets.only(right: ZapTokens.space8),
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
          const SizedBox(height: ZapTokens.space16),
          Text(
            'Accent Color',
            style: ZapTokens.titleMd.copyWith(
              color: ZapTokens.textFor(context),
            ),
          ),
          const SizedBox(height: ZapTokens.space8),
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
                            ? ZapTokens.textFor(context)
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: ZapTokens.glow(swatch.color, 12),
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: ZapTokens.space16),
          ZapListTile(
            leading:
                const Icon(Icons.language_rounded, color: ZapTokens.signalBlue),
            title: 'Language',
            subtitle: 'Preferred language',
            trailing: AppSignalBuilder(() {
              return DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: localeService.locale.value.languageCode,
                  dropdownColor: ZapTokens.cardFor(context),
                  style: ZapTokens.bodyMd.copyWith(
                    color: ZapTokens.textFor(context),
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
