import 'package:flutter/material.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';

/// Reusable bottom sheet / dialog wrapper.
///
/// Props: `title`, `body`, and optional `actions`.
///
/// Example:
/// ```dart
/// ZapDialogSheet.show(context: context, title: 'Confirm', body: Text('...'))
/// ```
class ZapDialogSheet extends StatelessWidget {
  final String? title;
  final Widget body;
  final List<Widget>? actions;

  const ZapDialogSheet({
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
    return ZapBottomSheet.show<T>(
      context: context,
      title: title,
      child: body,
      actions: actions,
      isScrollControlled: isScrollControlled,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZapBottomSheet(title: title, actions: actions, child: body);
  }
}
