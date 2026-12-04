import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/core/widgets/app_icon_button.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Branded QR code card with an optional copy action.
class AppQRCard extends StatelessWidget {
  final String data;
  final double size;
  final VoidCallback? onCopy;
  final Widget? center;

  const AppQRCard({
    super.key,
    required this.data,
    this.size = 240,
    this.onCopy,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(AppTokens.space16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(AppTokens.space16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTokens.r20),
              border: Border.all(color: AppTokens.subtleBorderFor(context)),
            ),
            child: QrImageView(
              data: data,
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
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTokens.r12),
            ),
            child: center ??
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(AssetDirectory.logoTransparent),
                ),
          ),
          if (onCopy != null)
            PositionedDirectional(
              end: 4,
              bottom: 4,
              child: AppIconButton(
                icon: LucideIcons.copy,
                tooltip: AppCopy.text('ui826bac69'),
                onTap: onCopy,
                size: 40,
              ),
            ),
        ],
      ),
    );
  }
}
