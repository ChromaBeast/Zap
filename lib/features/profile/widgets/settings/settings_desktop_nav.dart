import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/widgets/settings/settings_sections.dart';

/// Left-hand section navigator for the wide (≥840) Settings layout.
class SettingsDesktopNav extends StatelessWidget {
  final List<SettingsSection> sections;
  final int selected;
  final ValueChanged<int> onSelect;

  const SettingsDesktopNav({
    super.key,
    required this.sections,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 24, 8, 24),
      itemCount: sections.length,
      separatorBuilder: (_, __) => const SizedBox(height: 2),
      itemBuilder: (context, index) {
        final section = sections[index];
        final active = index == selected;
        final accent = AppTokens.accentFor(context);
        final ink = active ? accent : AppTokens.textFor(context);
        return Material(
          color: active ? accent.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTokens.r12),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTokens.r12),
            onTap: () => onSelect(index),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              child: Row(
                children: [
                  Icon(
                    section.icon,
                    size: 18,
                    color: active ? accent : AppTokens.mutedTextFor(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      section.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.titleMd.copyWith(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
