import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onBack;

  const SearchHeader({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZapTokens.space8,
        ZapTokens.space8,
        ZapTokens.space16,
        ZapTokens.space8,
      ),
      child: Row(
        children: [
          ZapIconButton(
            icon: LucideIcons.chevronLeft,
            tooltip: 'Back',
            onTap: onBack,
          ),
          const SizedBox(width: ZapTokens.space8),
          Expanded(
            child: Hero(
              tag: 'global-search',
              child: ZapSearchBar(
                controller: controller,
                autoFocus: true,
                hint: 'Search devices, friends, history',
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyQueryState extends StatelessWidget {
  final List<String> recentSearches;
  final ValueChanged<String> onSelect;

  const EmptyQueryState({
    super.key,
    required this.recentSearches,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        ZapTokens.space16,
        ZapTokens.space16,
        ZapTokens.space16,
        ZapTokens.space40,
      ),
      children: [
        const ZapEmptyState(
          iconData: LucideIcons.search,
          headline: 'Search Zap',
          subtext: 'Find nearby devices, friends, and previous transfers.',
        ),
        const SizedBox(height: ZapTokens.space24),
        const ZapSectionHeader(title: 'Recent Searches', dim: true),
        for (final item in recentSearches)
          ZapSettingsTile(
            icon: LucideIcons.history,
            title: item,
            onTap: () => onSelect(item),
            trailing: const Icon(LucideIcons.arrowUpRight, size: 18),
          ),
      ],
    );
  }
}

class SearchSection extends StatelessWidget {
  final String title;
  final int count;
  final List<Widget> children;

  const SearchSection({
    super.key,
    required this.title,
    required this.count,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: ZapTokens.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZapSectionHeader(title: '$title ($count)', dim: true),
          const SizedBox(height: ZapTokens.space4),
          for (var i = 0; i < children.length; i++)
            StaggeredResult(index: i, child: children[i]),
          if (count > children.length)
            Align(
              alignment: Alignment.centerLeft,
              child: ZapButton(
                label: 'See all $count',
                variant: ZapButtonVariant.ghost,
                size: ZapButtonSize.sm,
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }
}

class StaggeredResult extends StatelessWidget {
  final int index;
  final Widget child;

  const StaggeredResult({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: ZapMotion.normal + Duration(milliseconds: index * 30),
      curve: ZapMotion.ease,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 16.0 * (1.0 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
