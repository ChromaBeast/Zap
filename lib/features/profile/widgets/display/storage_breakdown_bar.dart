import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

class StorageSegment {
  const StorageSegment(this.label, this.bytes, this.color);

  final String label;
  final int bytes;
  final Color color;
}

/// A proportional bar of what was transferred, with a dot legend below.
class StorageBreakdownBar extends StatelessWidget {
  const StorageBreakdownBar({super.key, required this.segments});

  final List<StorageSegment> segments;

  @override
  Widget build(BuildContext context) {
    final total = segments.fold<int>(0, (sum, s) => sum + s.bytes);
    if (total == 0) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          child: SizedBox(
            height: 8,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final s in segments.where((s) => s.bytes > 0))
                  Expanded(
                    flex: (s.bytes * 1000 ~/ total).clamp(1, 1000),
                    child: ColoredBox(color: s.color),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Wrap(
          spacing: AppTokens.space16,
          runSpacing: AppTokens.space4,
          children: [
            for (final s in segments.where((s) => s.bytes > 0))
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: s.color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    s.label,
                    style: AppTokens.bodyMd.copyWith(
                      fontSize: 13,
                      color: AppTokens.mutedTextFor(context),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
