import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/shared/services/system/locale/app_language_names.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

class AppearanceSettingsCard extends ConsumerWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ctrl = ref.watch(themeSettingsProvider);
    final locale = ref.watch(localeServiceProvider);
    // Following the device can leave the theme data unchanged, so listen to
    // the settings themselves rather than only to Theme.
    return ListenableBuilder(
      listenable: Listenable.merge([ctrl, locale.locale]),
      builder: (context, _) => _buildCard(context, ctrl, locale),
    );
  }

  Widget _buildCard(
      BuildContext context, ThemeSettingsState ctrl, LocaleService locale) {
    final activeLangName = appLanguageName(locale.locale.value.languageCode);

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          AppSettingsTile(
            icon: ctrl.isSuperDark
                ? LucideIcons.moon_star
                : (ctrl.isDark
                    ? LucideIcons.moon
                    : LucideIcons.sun),
            title: AppCopy.text('ui4eaf7c92'),
            subtitle: ctrl.followsDevice
                ? AppCopy.text('uiThemeMatchDevice')
                : ctrl.selection.label,
            trailing: const AppSettingsChevron(),
            onTap: () => ThemePickerSheet.show(context),
          ),
          const SettingsHairlineDivider(),
          AppSettingsTile(
            icon: LucideIcons.languages,
            title: AppCopy.text('ui9a73db9b'),
            subtitle: AppCopy.text('uid238c97c', [(activeLangName).toString()]),
            trailing: const AppSettingsChevron(),
            onTap: () => LanguagePickerSheet.show(context),
          ),
        ],
      ),
    );
  }
}
