import 'package:material_ui/material_ui.dart';

/// Row separator inside settings cards. The redesign separates rows by
/// spacing only (no hairlines), so this renders a 0-height gap; [inset] is
/// kept for call-site compatibility.
class SettingsHairlineDivider extends StatelessWidget {
  final bool inset;

  const SettingsHairlineDivider({super.key, this.inset = true});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
