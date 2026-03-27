import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/qr_share/services/qr_module_manager.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

class ShowQrScreen extends StatelessWidget {
  const ShowQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final devService = Get.find<DeviceService>();
    final authService = Get.find<AuthService>();
    final myId = devService.currentDeviceId ?? 'unknown';
    final myUid = authService.currentUser?.uid;
    final name = authService.currentUser?.displayName?.trim().isNotEmpty == true
        ? authService.currentUser!.displayName!.trim()
        : authService.currentUser?.email?.split('@').first ?? 'My Device';
    final data = myUid == null || myId == 'unknown'
        ? null
        : 'unishare://connect?id=$myId&name=${Uri.encodeComponent(name)}&uid=$myUid';

    final qrManager = QRModuleManager.to;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const CustomAppBar(
              title: 'My QR Code',
              implyLeading: true,
            ),
            Expanded(
              child: Center(
                child: data == null
                    ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(
                              Icons.qr_code_rounded,
                              size: 72,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 20),
                            Text(
                              'QR setup is not ready yet',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Please wait for device registration to finish, then open this screen again.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          qrManager.generateQRCode(data, size: 250.0),
                          const SizedBox(height: 20),
                          const Text(
                            'Scan to Connect',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('ID: $myId'),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 32),
                            child: Text(
                              'Ask the sender to scan this code from their device.\n\n$data',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.center,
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
