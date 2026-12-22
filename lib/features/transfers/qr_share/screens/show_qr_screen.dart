import 'package:zap/l10n/app_copy.dart';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

part 'show_qr_not_ready_view.dart';
part 'show_qr_identity_card.dart';

class ShowQrScreen extends StatefulWidget {
  const ShowQrScreen({super.key});

  @override
  State<ShowQrScreen> createState() => _ShowQrScreenState();
}

class _ShowQrScreenState extends State<ShowQrScreen> {
  bool _showDetails = false;
  bool _copied = false;
  bool _isRetrying = false;

  @override
  Widget build(BuildContext context) {
    final qrData = _connectionData();

    return AppScaffold(
      ambient: AmbientMode.none,
      padding: EdgeInsets.zero,
      safeArea: false,
      appBar: AppAppBar(
        contentMaxWidth: 512,
        title: _TitleBlock(
          title: AppCopy.text('uicc19f4c0'),
          subtitle: AppCopy.text('qrScanToConnect'),
        ),
        actions: [
          AppIconButton(
            icon: LucideIcons.share_2,
            tooltip: AppCopy.text('uiShareConnectionLink'),
            semanticLabel: AppCopy.text('uiShareConnectionLink'),
            onTap: () => _share(qrData.data),
          ),
          const SizedBox(width: AppTokens.space12),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Budget for identity row, copy button, details toggle and gaps
            // so the scannable code fits on screen, even in landscape.
            const reservedHeight = 300.0;
            final qrSize = math
                .min(
                  (constraints.maxHeight - reservedHeight).clamp(180.0, 300.0),
                  constraints.maxWidth - 80,
                )
                .toDouble();
            return Align(
              alignment: Alignment.topCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16, vertical: AppTokens.space8),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: qrData.data == null
                      ? _buildNotReadyState(qrData)
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppEntranceStagger(
                              delay: Duration.zero,
                              child: _QrIdentityCard(
                                qrData: qrData,
                                qrSize: qrSize,
                              ),
                            ),
                            const SizedBox(height: AppTokens.space16),
                            AppEntranceStagger(
                              delay: const Duration(milliseconds: 100),
                              child: _buildConnectionCodeRow(
                                  qrData.deviceId, qrData.data),
                            ),
                            const SizedBox(height: AppTokens.space8),
                            AppEntranceStagger(
                              delay: const Duration(milliseconds: 200),
                              child: _buildDetailsExpandable(qrData.data!),
                            ),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildConnectionCodeRow(String deviceId, String? fullData) {
    return AppButton(
      variant: AppButtonVariant.secondary,
      fullWidth: true,
      icon: _copied ? LucideIcons.check : LucideIcons.copy,
      label: AppCopy.text('uia15f37e4'),
      onTap: () => _copy(fullData ?? deviceId),
    );
  }

  Widget _buildDetailsExpandable(String data) {
    final accent = AppTokens.accentFor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextButton.icon(
          onPressed: () => setState(() => _showDetails = !_showDetails),
          iconAlignment: IconAlignment.end,
          icon: Icon(
            _showDetails ? LucideIcons.chevron_up : LucideIcons.chevron_down,
            size: 18,
            color: accent,
          ),
          label: Text(
            _showDetails
                ? AppCopy.text('ui8aa23e3f')
                : AppCopy.text('uidc152062'),
            style: AppTokens.bodyMd.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        AnimatedSize(
          duration: AppMotion.quick,
          curve: AppMotion.ease,
          child: _showDetails
              ? Padding(
                  padding: const EdgeInsets.only(top: AppTokens.space8),
                  child: AppCard(
                    child: SelectableText(
                      data,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildNotReadyState(_ConnectionQrData qrData) {
    return _ShowQrNotReadyView(
      qrData: qrData,
      isRetrying: _isRetrying,
      onRetry: _retryConnectionData,
    );
  }

  Future<void> _retryConnectionData() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    setState(() => _isRetrying = false);
  }

  _ConnectionQrData _connectionData() {
    final devService = Zap.find<DeviceService>();
    final authService = Zap.find<AuthService>();
    final deviceId = devService.currentDeviceId ?? 'unknown';
    final uid = authService.currentUser?.uid;
    final user = authService.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'My device';
    final data = uid == null || deviceId == 'unknown'
        ? null
        : 'Zap://connect?id=$deviceId&name=${Uri.encodeComponent(displayName)}&uid=$uid';
    return _ConnectionQrData(
      data: data,
      deviceId: deviceId,
      displayName: displayName,
      photoUrl: user?.photoURL,
      signedIn: uid != null,
    );
  }

  Future<void> _share(String? data) async {
    if (data == null) return;
    try {
      await SharePlus.instance.share(ShareParams(text: data));
    } catch (_) {
      // Platforms without a share sheet: fall back to the clipboard.
      await Clipboard.setData(ClipboardData(text: data));
      AppToast.success(AppCopy.text('ui9662f8e6'));
    }
  }

  Future<void> _copy(String data) async {
    await Clipboard.setData(ClipboardData(text: data));
    HapticFeedback.lightImpact();
    setState(() => _copied = true);
    AppToast.success(AppCopy.text('ui81adfaaa'));
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _copied = false);
    }
  }
}

class _ConnectionQrData {
  final String? data;
  final String deviceId;
  final String displayName;
  final String? photoUrl;
  final bool signedIn;
  const _ConnectionQrData({
    required this.data,
    required this.deviceId,
    required this.displayName,
    this.photoUrl,
    required this.signedIn,
  });
}
