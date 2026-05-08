import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/profile/widgets/settings/app_color_tile.dart';
import 'package:zap/features/profile/widgets/settings/settings_choice_tile.dart';
import 'package:zap/features/profile/widgets/settings/settings_tile.dart';
import 'package:zap/features/profile/widgets/settings/theme_toggle_tile.dart';
import 'package:zap/features/profile/widgets/sheets/receive_defaults_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

part 'settings_screen_cards.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final ReceivePreferencesService _receivePreferences;
  late DuplicateNamePolicy _duplicatePolicy;

  @override
  void initState() {
    super.initState();
    _receivePreferences = ref.read(receivePreferencesServiceProvider);
    _duplicatePolicy = _receivePreferences.duplicatePolicy;
  }

  void _selectDuplicatePolicy(DuplicateNamePolicy policy) {
    if (_duplicatePolicy == policy) return;
    setState(() => _duplicatePolicy = policy);
    _receivePreferences.updateDefaults(duplicatePolicy: policy);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: CustomAppBar(
                  title: 'Settings',
                  implyLeading: true,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: ResponsiveContent(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(0, 8, 0, 120 + bottomInset),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _TransportOverrideCard(),
                          SettingsTile(
                            icon: Icons.folder_open_rounded,
                            title: 'More Receive Defaults',
                            subtitle:
                                'Manage save folder, auto-open, trusted receives, and device auto-accept.',
                            onTap: ReceiveDefaultsSheet.show,
                          ),
                          SettingsTile(
                            icon: Icons.checklist_rtl_rounded,
                            title: 'Transfer Setup Checklist',
                            subtitle:
                                'Verify permissions and readiness before sharing.',
                            onTap: () => context.push(AppRoutes.setupChecklist),
                          ),
                          _DuplicateBehaviorCard(
                            selectedPolicy: _duplicatePolicy,
                            onSelect: _selectDuplicatePolicy,
                          ),
                          const AppColorTile(),
                          const ThemeModeTile(),
                          _LanguageCard(
                            localeService: ref.watch(localeServiceProvider),
                            l10n: AppLocalizations.of(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
