import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import '../models/radar_filter.dart';

class RadarFilterChips extends StatelessWidget {
  final RadarFilter selectedFilter;
  final ValueChanged<RadarFilter> onFilterChanged;

  const RadarFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
      child: Row(
        children: RadarFilter.values.map((filter) {
          final label = filter.name[0].toUpperCase() + filter.name.substring(1);
          return Padding(
            key: ValueKey(filter),
            padding: const EdgeInsets.only(right: ZapTokens.space8),
            child: ZapChip(
              label: label,
              isSelected: selectedFilter == filter,
              onTap: () => onFilterChanged(filter),
            ),
          );
        }).toList(),
      ),
    );
  }
}
