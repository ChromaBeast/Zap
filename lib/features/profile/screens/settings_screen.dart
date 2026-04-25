import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/profile/widgets/settings/app_color_tile.dart';
import 'package:zap/features/profile/widgets/settings/settings_choice_tile.dart';
import 'package:zap/features/profile/widgets/settings/settings_tile.dart';
import 'package:zap/features/profile/widgets/settings/theme_toggle_tile.dart';
import 'package:zap/features/profile/widgets/sheets/receive_defaults_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/direct/transfer_transport_override_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final ReceivePreferencesService _receivePreferences;
  late DuplicateNamePolicy _duplicatePolicy;

  @override
  void initState() {
    super.initState();
    _receivePreferences = Get.find<ReceivePreferencesService>();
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
                            onTap: () => Get.toNamed(AppRoutes.setupChecklist),
                          ),
                          _DuplicateBehaviorCard(
                            selectedPolicy: _duplicatePolicy,
                            onSelect: _selectDuplicatePolicy,
                          ),
                          const AppColorTile(),
                          const ThemeModeTile(),
                          _LanguageCard(
                            localeService: Get.find<LocaleService>(),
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

class _LanguageCard extends StatelessWidget {
  const _LanguageCard({
    required this.localeService,
    required this.l10n,
  });

  final LocaleService localeService;
  final AppLocalizations? l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.settingsLanguage ?? 'Language',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            Obx(() {
              final current = localeService.locale.value.languageCode;
              return Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: Text(l10n?.languageEnglish ?? 'English'),
                      selected: current == 'en',
                      onSelected: (_) =>
                          localeService.setLocale(const Locale('en')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ChoiceChip(
                      label: Text(l10n?.languageHindi ?? 'Hindi'),
                      selected: current == 'hi',
                      onSelected: (_) =>
                          localeService.setLocale(const Locale('hi')),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _TransportOverrideCard extends StatelessWidget {
  const _TransportOverrideCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = titleColor.withValues(alpha: 0.62);
    final transportOverride = Get.find<TransferTransportOverrideService>();

    return Obx(() {
      final selected = transportOverride.overrideMode;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.wifi_rounded, color: accent),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Remote Share Connection Mode',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Use Auto for normal transfers, Force Direct on the same Wi-Fi, or Force Relay to skip slow NAT probing on restrictive networks.',
                          style: TextStyle(
                            color: subtitleColor,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SettingsChoiceTile(
                title: 'Auto',
                subtitle: 'Pick the fastest route and fall back automatically.',
                icon: Icons.auto_awesome_rounded,
                selected: selected == TransferTransportOverride.auto,
                accentColor: accent,
                onTap: () => transportOverride
                    .setOverride(TransferTransportOverride.auto),
              ),
              const SizedBox(height: 10),
              SettingsChoiceTile(
                title: 'Force Direct',
                subtitle: 'Skip relay and prefer direct peer-to-peer paths.',
                icon: Icons.wifi_tethering_rounded,
                selected: selected == TransferTransportOverride.forceDirect,
                accentColor: accent,
                onTap: () => transportOverride
                    .setOverride(TransferTransportOverride.forceDirect),
              ),
              const SizedBox(height: 10),
              SettingsChoiceTile(
                title: 'Force Relay',
                subtitle:
                    'Use relay immediately when direct setup is the slow part.',
                icon: Icons.hub_rounded,
                selected: selected == TransferTransportOverride.forceRelay,
                accentColor: accent,
                onTap: () => transportOverride
                    .setOverride(TransferTransportOverride.forceRelay),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _DuplicateBehaviorCard extends StatelessWidget {
  const _DuplicateBehaviorCard({
    required this.selectedPolicy,
    required this.onSelect,
  });

  final DuplicateNamePolicy selectedPolicy;
  final ValueChanged<DuplicateNamePolicy> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    final titleColor = theme.colorScheme.onSurface;
    final subtitleColor = titleColor.withValues(alpha: 0.62);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.file_copy_outlined,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Duplicate File Behavior',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Choose what happens when an incoming file already exists in the destination folder.',
                        style: TextStyle(
                          color: subtitleColor,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SettingsChoiceTile(
              title: 'Keep both',
              subtitle: 'Rename the incoming file so both copies are saved.',
              icon: Icons.copy_rounded,
              selected: selectedPolicy == DuplicateNamePolicy.rename,
              accentColor: accent,
              onTap: () => onSelect(DuplicateNamePolicy.rename),
            ),
            const SizedBox(height: 10),
            SettingsChoiceTile(
              title: 'Replace existing',
              subtitle: 'Overwrite the file that is already in the folder.',
              icon: Icons.sync_alt_rounded,
              selected: selectedPolicy == DuplicateNamePolicy.replace,
              accentColor: accent,
              onTap: () => onSelect(DuplicateNamePolicy.replace),
            ),
            const SizedBox(height: 10),
            SettingsChoiceTile(
              title: 'Do not accept duplicate',
              subtitle:
                  'Skip incoming files when the same name already exists.',
              icon: Icons.block_rounded,
              selected: selectedPolicy == DuplicateNamePolicy.skip,
              accentColor: accent,
              onTap: () => onSelect(DuplicateNamePolicy.skip),
            ),
          ],
        ),
      ),
    );
  }
}
