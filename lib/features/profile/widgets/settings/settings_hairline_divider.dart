import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Row divider inside settings cards, inset to line up with row titles.
class SettingsHairlineDivider extends StatelessWidget {
  final bool inset;

  const SettingsHairlineDivider({super.key, this.inset = true});

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: EdgeInsets.only(left: inset ? 68 : AppTokens.space16),
        color: AppTokens.subtleBorderFor(context),
      );
}
