import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/features/profile/widgets/settings/desktop_settings_card.dart';
import 'package:zap/features/profile/widgets/settings/desktop_update_settings_card.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/widgets/settings/settings_desktop_nav.dart';
import 'package:zap/features/profile/widgets/settings/settings_section_label.dart';
import 'package:zap/features/profile/widgets/settings/settings_sections.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _sectionKeys = <int, GlobalKey>{};
  int _selected = 0;

  GlobalKey _keyFor(int index) =>
      _sectionKeys.putIfAbsent(index, GlobalKey.new);

  void _jumpTo(int index) {
    setState(() => _selected = index);
    final target = _sectionKeys[index]?.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: AppTokens.normal,
        curve: AppTokens.ease,
      );
    }
  }

  List<Widget> _content(List<SettingsSection> sections) => [
        if (CapabilityDetector.hasNativeUpdateSupport()) ...[
          const DesktopSettingsCard(),
          const DesktopUpdateSettingsCard(),
        ],
        for (var i = 0; i < sections.length; i++) ...[
          SettingsSectionLabel(sections[i].title, key: _keyFor(i)),
          const SizedBox(height: AppTokens.space8),
          sections[i].card,
          const SizedBox(height: AppTokens.space24),
        ],
        const SizedBox(height: AppTokens.space16),
        const Center(child: AppVersionLabel()),
        const SizedBox(height: AppTokens.space48),
      ];

  Widget _list(List<SettingsSection> sections, EdgeInsets padding) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: padding,
          sliver: SliverList(
            delegate: SliverChildListDelegate(_content(sections)),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = buildSettingsSections();
    return AppScaffold(
      ambient: AmbientMode.none,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      appBar: AppAppBar(
        // The two-pane layout fills the window; the bar follows it.
        contentMaxWidth: appUsesTwoPaneLayout(MediaQuery.sizeOf(context).width)
            ? double.infinity
            : null,
        titleText: AppCopy.text('ui4b058728'),
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        if (!appUsesTwoPaneLayout(constraints.maxWidth)) {
          return ResponsiveContent(
            padding: EdgeInsets.zero,
            child: _list(sections, const EdgeInsets.all(AppTokens.space16)),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 260,
              child: SettingsDesktopNav(
                sections: sections,
                selected: _selected,
                onSelect: _jumpTo,
              ),
            ),
            Container(width: 1, color: AppTokens.subtleBorderFor(context)),
            Expanded(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: _list(
                    sections,
                    const EdgeInsets.fromLTRB(32, 24, 32, 24),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
