import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/locale/app_language_names.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    final followsDevice = localeService.followsDevice.value;

    final languages = [
      for (final entry in appLanguageNames.entries)
        (code: entry.key, label: entry.value),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PickerOption(
          selected: followsDevice,
          icon: LucideIcons.smartphone,
          title: AppCopy.text('uiLanguageMatchDevice'),
          onTap: () {
            localeService.followDevice();
            Navigator.pop(context);
          },
        ),
        ...languages.map((lang) {
          final isSelected = !followsDevice && currentLang == lang.code;

          return _PickerOption(
            selected: isSelected,
            icon: LucideIcons.languages,
            title: lang.label,
            onTap: () {
              localeService.setLocale(Locale(lang.code));
              Navigator.pop(context);
            },
          );
        }),
      ],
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
        icon: LucideIcons.sun,
        subtitle: AppCopy.text('ui6afed25'),
      ),
      (
        selection: AppThemeSelection.dark,
        icon: LucideIcons.moon,
        subtitle: AppCopy.text('ui55e3ba2f'),
      ),
      (
        selection: AppThemeSelection.superDark,
        icon: LucideIcons.moon_star,
        subtitle: AppCopy.text('uif6fe6860'),
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _PickerOption(
          selected: ctrl.followsDevice,
          icon: LucideIcons.sun_moon,
          title: AppCopy.text('uiThemeMatchDevice'),
          subtitle: AppCopy.text('uiThemeMatchDeviceHint'),
          onTap: () {
            ctrl.followDevice();
            Navigator.pop(context);
          },
        ),
        ...themes.map((t) {
          final isSelected =
              !ctrl.followsDevice && currentSelection == t.selection;

          return _PickerOption(
            selected: isSelected,
            icon: t.icon,
            title: t.selection.label,
            subtitle: t.subtitle,
            onTap: () {
              ctrl.setSelection(t.selection);
              Navigator.pop(context);
            },
          );
        }),
      ],
    );
  }
}

/// Selectable option card used by the theme and language sheets.
class _PickerOption extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _PickerOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AppTokens.accentFor(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Material(
        color: selected
            ? accent.withValues(alpha: AppTokens.isDark(context) ? 0.18 : 0.10)
            : AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
        clipBehavior: Clip.antiAlias,
        child: AppListTile(
          onTap: onTap,
          leading: selected
              ? Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTokens.brandFill,
                    borderRadius: BorderRadius.circular(AppTokens.r12),
                  ),
                  child: Icon(icon, size: 20, color: Colors.white),
                )
              : AppSettingsIconTile(icon: icon),
          title: title,
          subtitle: subtitle,
          trailing:
              selected ? Icon(LucideIcons.circle_check, color: accent) : null,
        ),
      ),
    );
  }
}
