import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// QR code on a white rounded tile with the brand mark in the centre.
class AppQRDisplay extends StatefulWidget {
  final String data;
  final double size;
  final bool branded;

  const AppQRDisplay({
    super.key,
    required this.data,
    this.size = 260,
    this.branded = true,
  });

  @override
  State<AppQRDisplay> createState() => _ZapQRDisplayState();
}

class _ZapQRDisplayState extends State<AppQRDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scaleController;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: AppMotion.spring),
    );

    _scaleController.forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final innerQrSize = widget.size - AppTokens.space32;
    final logoSize = (widget.size * 0.17).clamp(32.0, 52.0);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Center(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Always white so the code stays scannable in dark mode.
              Container(
                width: widget.size,
                height: widget.size,
                padding: const EdgeInsets.all(AppTokens.space16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTokens.r20),
                  border: Border.all(color: AppTokens.subtleBorderFor(context)),
                ),
                child: SizedBox(
                  width: innerQrSize,
                  height: innerQrSize,
                  child: QrImageView(
                    data: widget.data,
                    padding: EdgeInsets.zero,
                    backgroundColor: Colors.white,
                    eyeStyle: QrEyeStyle(
                      color: AppColorSchemes.light.onSurface,
                      eyeShape: QrEyeShape.square,
                    ),
                    dataModuleStyle: QrDataModuleStyle(
                      color: AppColorSchemes.light.onSurface,
                      dataModuleShape: QrDataModuleShape.circle,
                    ),
                  ),
                ),
              ),
              if (widget.branded)
                Container(
                  width: logoSize,
                  height: logoSize,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppTokens.r12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(logoSize * 0.16),
                    child: Image.asset(AssetDirectory.logoTransparent),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
