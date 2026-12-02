import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

/// Placeholder for the device picker while home warms up: a section title
/// line and one card, roughly the picker's resting size, so nothing jumps
/// when the real section arrives.
class HomeWarmupSectionStack extends StatelessWidget {
  const HomeWarmupSectionStack({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppLoadingSkeleton(width: 120, height: 14),
        SizedBox(height: AppTokens.space12),
        AppLoadingSkeleton(height: 72, radius: AppTokens.r20),
      ],
    );
  }
}
