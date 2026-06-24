import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/app_color.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';

class AccentColorPickerSheet extends ConsumerWidget {
  const AccentColorPickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return ZapBottomSheet.show<void>(
      context: context,
      title: 'Select Accent Color',
      child: const AccentColorPickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final swatches = [
      (color: ZapTokens.signalBlue, appColor: AppColor.blue, label: 'Voltage'),
      (color: const Color(0xFF00B0FF), appColor: AppColor.blue, label: 'Ocean'),
      (color: ZapTokens.signalPurple, appColor: AppColor.indigo, label: 'Circuit'),
      (color: const Color(0xFF9C27B0), appColor: AppColor.indigo, label: 'Royal'),
      (color: ZapTokens.signalRose, appColor: AppColor.violet, label: 'Afterburn'),
      (color: ZapTokens.signalAmber, appColor: AppColor.violet, label: 'Orange'),
    ];

    final box = GetStorage();
    final activeSwatchIndex = box.read<int>('zap_accent_color_index') ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZapTokens.space12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: ZapTokens.space16,
            runSpacing: ZapTokens.space16,
            alignment: WrapAlignment.center,
            children: List.generate(swatches.length, (index) {
              final swatch = swatches[index];
              final isSelected = activeSwatchIndex == index;

              return InkWell(
                onTap: () {
                  box.write('zap_accent_color_index', index);
                  ctrl.setAppColor(swatch.appColor);
                  Navigator.pop(context);
                },
                borderRadius: BorderRadius.circular(ZapTokens.r16),
                child: Container(
                  width: 88,
                  padding: const EdgeInsets.all(ZapTokens.space12),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? swatch.color.withValues(alpha: 0.08)
                        : ZapTokens.elevatedFor(context),
                    borderRadius: BorderRadius.circular(ZapTokens.r16),
                    border: Border.all(
                      color: isSelected ? swatch.color : ZapTokens.borderFor(context),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: swatch.color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(color: Colors.white, width: 2)
                              : null,
                          boxShadow: [
                            if (isSelected)
                              BoxShadow(
                                color: swatch.color.withValues(alpha: 0.4),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                          ],
                        ),
                        child: isSelected
                            ? const Icon(Icons.check, color: Colors.white, size: 16)
                            : null,
                      ),
                      const SizedBox(height: ZapTokens.space8),
                      Text(
                        swatch.label,
                        style: ZapTokens.label.copyWith(
                          color: ZapTokens.textFor(context),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 11,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class LanguagePickerSheet extends ConsumerWidget {
  const LanguagePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return ZapBottomSheet.show<void>(
      context: context,
      title: 'Select Language',
      child: const LanguagePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeService = ref.watch(localeServiceProvider);
    final currentLang = localeService.locale.value.languageCode;

    final languages = [
      (code: 'en', label: 'English'),
      (code: 'hi', label: 'Hindi (हिन्दी)'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: languages.map((lang) {
        final isSelected = currentLang == lang.code;

        return ListTile(
          onTap: () {
            localeService.setLocale(Locale(lang.code));
            Navigator.pop(context);
          },
          leading: Icon(
            Icons.language_rounded,
            color: isSelected ? ZapTokens.signalPurple : ZapTokens.mutedTextFor(context),
          ),
          title: Text(
            lang.label,
            style: ZapTokens.titleMd.copyWith(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: ZapTokens.textFor(context),
            ),
          ),
          trailing: isSelected
              ? const Icon(Icons.check_circle_rounded, color: ZapTokens.signalPurple)
              : null,
        );
      }).toList(),
    );
  }
}
