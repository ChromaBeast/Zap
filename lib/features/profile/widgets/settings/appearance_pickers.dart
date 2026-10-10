import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class LanguagePickerSheet extends ConsumerWidget {
  const LanguagePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('ui8a2b0259'),
      child: const LanguagePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localeService = ref.watch(localeServiceProvider);
    final currentLang = localeService.locale.value.languageCode;

    final languages = [
      (code: 'en', label: AppCopy.text('ui1b9ae0bb')),
      (code: 'hi', label: 'हिंदी')
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: languages.map((lang) {
        final isSelected = currentLang == lang.code;

        return AppListTile(
          onTap: () {
            localeService.setLocale(Locale(lang.code));
            Navigator.pop(context);
          },
          leading: Icon(
            Icons.language_rounded,
            color: isSelected
                ? AppTokens.signalBlue
                : AppTokens.mutedTextFor(context),
          ),
          title: lang.label,
          trailing: isSelected
              ? const Icon(Icons.check_circle_rounded,
                  color: AppTokens.signalBlue)
              : null,
        );
      }).toList(),
    );
  }
}

class ThemePickerSheet extends ConsumerWidget {
  const ThemePickerSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('uif93c7238'),
      child: const ThemePickerSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final currentSelection = ctrl.selection;

    final themes = [
      (
        selection: AppThemeSelection.light,
        icon: Icons.light_mode_rounded,
        subtitle: AppCopy.text('ui6afed25'),
      ),
      (
        selection: AppThemeSelection.dark,
        icon: Icons.dark_mode_rounded,
        subtitle: AppCopy.text('ui55e3ba2f'),
      ),
      (
        selection: AppThemeSelection.superDark,
        icon: Icons.brightness_2_rounded,
        subtitle: AppCopy.text('uif6fe6860'),
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: themes.map((t) {
        final isSelected = currentSelection == t.selection;

        return AppListTile(
          onTap: () {
            ctrl.setSelection(t.selection);
            Navigator.pop(context);
          },
          leading: Icon(
            t.icon,
            color: isSelected
                ? AppTokens.signalBlue
                : AppTokens.mutedTextFor(context),
          ),
          title: t.selection.label,
          subtitle: t.subtitle,
          trailing: isSelected
              ? const Icon(
                  Icons.check_circle_rounded,
                  color: AppTokens.signalBlue,
                )
              : null,
        );
      }).toList(),
    );
  }
}
