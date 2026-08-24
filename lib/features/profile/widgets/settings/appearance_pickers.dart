import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';

class LanguagePickerSheet extends ConsumerWidget {
  const LanguagePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      title: 'Select language',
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
            color: isSelected ? AppTokens.signalBlue : AppTokens.mutedTextFor(context),
          ),
          title: Text(
            lang.label,
            style: AppTokens.titleMd.copyWith(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: AppTokens.textFor(context),
            ),
          ),
          trailing: isSelected
              ? const Icon(Icons.check_circle_rounded, color: AppTokens.signalBlue)
              : null,
        );
      }).toList(),
    );
  }
}
