import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_sheet_header.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/shared/state/zap.dart';

/// Elevated sheet shell for profile/settings sheets: drag handle,
/// 22/700 title with close button, optional muted subtitle.
class ProfileSheetScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;

  const ProfileSheetScaffold({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    // The fill runs to the screen edge; the safe area is padding inside it.
    return Container(
      constraints: BoxConstraints(maxHeight: Zap.height * 0.88),
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppTokens.r28),
        ),
        boxShadow: AppTokens.shadowMd,
      ),
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BottomSheetDragHandle(),
          AppSheetHeader(title: title),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Flexible(
            child: SingleChildScrollView(child: child),
          ),
        ],
      ),
    );
  }
}
