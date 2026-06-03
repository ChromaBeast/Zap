import 'package:flutter/widgets.dart';
import 'package:zap/core/widgets/zap_qr_card.dart';

class ZapQRDisplay extends StatelessWidget {
  final String data;
  final double size;
  final bool branded;

  const ZapQRDisplay({
    super.key,
    required this.data,
    this.size = 240,
    this.branded = true,
  });

  @override
  Widget build(BuildContext context) {
    return ZapQRCard(
      data: data,
      size: size,
      center: branded ? null : const SizedBox.shrink(),
    );
  }
}
