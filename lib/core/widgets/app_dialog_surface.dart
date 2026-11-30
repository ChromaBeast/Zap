import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_sheet_header.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Desktop-adapted modal dialog surface for large screens and Windows.
class AppDialogSurface extends StatelessWidget {
  final String? title;
  final Widget child;
  final List<Widget>? actions;

  const AppDialogSurface({
    super.key,
    this.title,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r28),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
        boxShadow: AppTokens.shadowMd,
      ),
      padding: const EdgeInsets.all(AppTokens.space24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            AppSheetHeader(title: title!),
            const SizedBox(height: AppTokens.space16),
          ],
          Flexible(child: SingleChildScrollView(child: child)),
          if (actions != null && actions!.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppTokens.space12,
              runSpacing: AppTokens.space8,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}
