import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// 11/600 uppercase group label that sits above a settings card.
class SettingsSectionLabel extends StatelessWidget {
  final String title;
  final Color? color;

  const SettingsSectionLabel(this.title, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 0),
      child: Text(
        title.toUpperCase(),
        style: AppTokens.label.copyWith(
          letterSpacing: AppTokens.trackingCaps,
          color: color ?? AppTokens.tertiaryTextFor(context),
        ),
      ),
    );
  }
}
