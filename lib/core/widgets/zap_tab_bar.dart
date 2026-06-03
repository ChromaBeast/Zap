import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

/// Pill-style TabBar used in dense Zap screens.
class ZapTabBar extends StatelessWidget {
  final List<String> tabs;
  final TabController? controller;
  final ValueChanged<int>? onTap;

  const ZapTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ZapTokens.space4),
      decoration: BoxDecoration(
        color: ZapTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(ZapTokens.rFull),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: ZapTokens.cardFor(context),
          borderRadius: BorderRadius.circular(ZapTokens.rFull),
          boxShadow: ZapTokens.glow(ZapTokens.signalBlue, 14),
        ),
        labelColor: ZapTokens.textFor(context),
        unselectedLabelColor: ZapTokens.mutedTextFor(context),
        labelStyle: ZapTokens.label,
        unselectedLabelStyle: ZapTokens.label,
        tabs: [for (final tab in tabs) Tab(text: tab)],
      ),
    );
  }
}
