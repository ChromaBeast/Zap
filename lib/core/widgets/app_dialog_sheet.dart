import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/app_bottom_sheet.dart';

/// Reusable bottom sheet / dialog wrapper.
///
/// Props: `title`, `body`, and optional `actions`.
///
/// Example:
/// ```dart
/// AppDialogSheet.show(context: context, title: 'Confirm', body: Text('...'))
/// ```
class AppDialogSheet extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;

  const AppDialogSheet({
    super.key,
    this.title,
    required this.body,
    this.actions,
  });

  static Future<T?> show<T>({
    required BuildContext context,
    String? title,
    required Widget body,
    List<Widget>? actions,
    bool isScrollControlled = false,
  }) {
    return AppBottomSheet.show<T>(
      context: context,
      title: title,
      child: body,
      actions: actions,
      isScrollControlled: isScrollControlled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheet(title: title, actions: actions, child: body);
  }
}
