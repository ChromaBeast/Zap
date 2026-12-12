import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';

/// Sheet drag handle: 36×4 pill in the quiet border tone.
class BottomSheetDragHandle extends StatelessWidget {
  const BottomSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    // Desktop presents sheets as dialogs, which have nothing to drag.
    if (isDesktopTarget) return const SizedBox.shrink();
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: AppTokens.borderFor(context),
            borderRadius: BorderRadius.circular(AppTokens.rFull),
          ),
        ),
      ),
    );
  }
}
