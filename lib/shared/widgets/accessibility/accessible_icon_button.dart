import 'package:flutter/material.dart';
import 'package:zap/core/widgets/widgets.dart';

class AccessibleIconButton extends StatelessWidget {
  const AccessibleIconButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return AppIconButton(
      icon: icon,
      semanticLabel: label,
      onTap: onPressed,
    );
  }
}
