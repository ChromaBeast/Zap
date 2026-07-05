import 'package:flutter/material.dart';

/// A premium, theme-aware bottom sheet drag handle widget.
class BottomSheetDragHandle extends StatelessWidget {
  const BottomSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 18),
        child: Container(
          width: 36,
          height: 4.5,
          decoration: BoxDecoration(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
    );
  }
}
