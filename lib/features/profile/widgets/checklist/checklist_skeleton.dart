import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_loading_skeleton.dart';

class ChecklistSkeleton extends StatelessWidget {
  const ChecklistSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Column(
        children: const [
          AppLoadingSkeleton(height: 80, radius: AppTokens.r20),
          SizedBox(height: AppTokens.space16),
          AppLoadingSkeleton(height: 56, radius: AppTokens.r16),
          SizedBox(height: AppTokens.space12),
          AppLoadingSkeleton(height: 56, radius: AppTokens.r16),
        ],
      ),
    );
  }
}
