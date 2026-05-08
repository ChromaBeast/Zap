import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/widgets/accessibility/accessible_icon_button.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

part 'show_qr_screen_content.dart';

class ShowQrScreen extends StatefulWidget {
  const ShowQrScreen({super.key});

  @override
  State<ShowQrScreen> createState() => _ShowQrScreenState();
}

class _ShowQrScreenState extends State<ShowQrScreen> {
  bool _showDetails = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final qrData = _connectionData();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            CustomAppBar(
              title: l10n?.qrMyCodeTitle ?? 'My QR Code',
              implyLeading: true,
              actions: [
                if (qrData.data != null)
                  AccessibleIconButton(
                    label: l10n?.qrCopyConnectionCode ?? 'Copy code',
                    icon: Icons.copy_rounded,
                    onPressed: () => _copy(qrData.data!, l10n),
                  ),
              ],
            ),
            Expanded(
              child: Center(
                child: qrData.data == null
                    ? _NotReadyState(l10n: l10n)
                    : _QrReadyState(
                        data: qrData.data!,
                        deviceId: qrData.deviceId,
                        displayName: qrData.displayName,
                        showDetails: _showDetails,
                        onCopy: () => _copy(qrData.data!, l10n),
                        onToggleDetails: () {
                          setState(() => _showDetails = !_showDetails);
                        },
                        l10n: l10n,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _ConnectionQrData _connectionData() {
    final devService = AppResources.find<DeviceService>();
    final authService = AppResources.find<AuthService>();
    final deviceId = devService.currentDeviceId ?? 'unknown';
    final uid = authService.currentUser?.uid;
    final user = authService.currentUser;
    final displayName = user?.displayName?.trim().isNotEmpty == true
        ? user!.displayName!.trim()
        : user?.email?.split('@').first ?? 'My Device';
    final data = uid == null || deviceId == 'unknown'
        ? null
        : 'AppResources://connect?id=$deviceId&name=${Uri.encodeComponent(displayName)}&uid=$uid';
    return _ConnectionQrData(
      data: data,
      deviceId: deviceId,
      displayName: displayName,
    );
  }

  Future<void> _copy(String data, AppLocalizations? l10n) async {
    await Clipboard.setData(ClipboardData(text: data));
    AppToast.success(l10n?.qrConnectionCodeCopied ?? 'Connection code copied');
  }
}
