import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapStatCard extends StatelessWidget {
  final String value;
  final String label;

  const ZapStatCard({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: ZapTokens.displayLg.copyWith(
            color: ZapTokens.signalBlue,
          ),
        ),
        const SizedBox(height: ZapTokens.space4),
        Text(
          label,
          style: ZapTokens.label.copyWith(
            color: ZapTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }
}
