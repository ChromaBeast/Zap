import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_loading_skeleton.dart';
import 'package:zap/l10n/app_copy.dart';

class ChecklistSkeleton extends StatelessWidget {
  const ChecklistSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // One "Loading…" announcement for the whole placeholder group.
    return Semantics(
      liveRegion: true,
      label: AppCopy.text('uic4e2f181'),
      excludeSemantics: true,
      child: const Padding(
        padding: EdgeInsets.all(AppTokens.space16),
        child: Column(
          children: [
            AppLoadingSkeleton(height: 80, radius: AppTokens.r20),
            SizedBox(height: AppTokens.space16),
            AppLoadingSkeleton(height: 56, radius: AppTokens.r16),
            SizedBox(height: AppTokens.space12),
            AppLoadingSkeleton(height: 56, radius: AppTokens.r16),
          ],
        ),
      ),
    );
  }
}
