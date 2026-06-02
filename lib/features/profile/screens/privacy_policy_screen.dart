import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: const ZapAppBar(titleText: 'Privacy Policy'),
      body: AppScreenBackground(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ZapSectionHeader(title: 'Zap Privacy Policy'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        'Last updated: March 2026\n\nZap uses your device permissions only for transfer-related features. Shared files move directly between devices and are not stored on our servers.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ZapSectionHeader(title: 'Information We Collect'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        'Camera access is used only for QR scanning. Local network and storage access are used only to discover devices and transfer files that you choose to send or receive.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ZapSectionHeader(title: 'Data Security'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        'Files are transferred directly between peers and are encrypted in transit. Zap does not inspect or keep the contents of the files you transfer.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ZapSectionHeader(title: 'Third-Party Services'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        'Firebase is used for authentication, signaling, and related app services. Those services may process basic account or operational data needed to run the app.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ZapSectionHeader(title: 'Contact Information'),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      child: Text(
                        'If you have any questions or feedback regarding our privacy policy, please reach out to us at ${SupportActions.supportEmail}.',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextPrimary(context),
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),
            // Sticky Footer
            Container(
              decoration: BoxDecoration(
                color: AppColors.getSurface(context),
                border: Border(
                  top: BorderSide(
                    color: AppColors.getBorder(context),
                    width: 1,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: ZapButton(
                        label: 'Copy Contact Email',
                        variant: ZapButtonVariant.ghost,
                        onTap: SupportActions.copySupportEmail,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ZapButton(
                        label: 'Open Full Policy',
                        variant: ZapButtonVariant.secondary,
                        onTap: () {
                          AppToast.success('Opening full policy in browser...');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
