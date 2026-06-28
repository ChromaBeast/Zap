import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Pill-style TabBar used in dense Zap screens.
class AppTabBar extends StatelessWidget {
  final List<String> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  const AppTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          boxShadow: AppTokens.glow(AppTokens.signalBlue, 14),
        ),
        labelColor: AppTokens.textFor(context),
        unselectedLabelColor: AppTokens.mutedTextFor(context),
        labelStyle: AppTokens.label,
        unselectedLabelStyle: AppTokens.label,
        tabs: [for (final tab in tabs) Tab(text: tab)],
      ),
    );
  }
}
