import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/core/services/device_service.dart';

class ShowQrScreen extends StatelessWidget {
  const ShowQrScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final devService = Get.find<DeviceService>();
    final myId = devService.currentDeviceId ?? 'unknown';

    // Construct URI: unishare://connect?id=...&name=...&uid=...
    final auth = Get.find<AuthService>();
    final uid = auth.currentUser?.uid ?? '';
    final name =
        devService.myDevices.firstWhereOrNull((d) => d.id == myId)?.name ??
            'Unknown Device';

    final data =
        'unishare://connect?id=$myId&name=${Uri.encodeComponent(name)}&uid=$uid';

    return Scaffold(
      appBar: AppBar(title: const Text('My QR Code')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            QrImageView(
              data: data,
              version: QrVersions.auto,
              size: 250.0,
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan to Connect',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text('ID: $myId'),
          ],
        ),
      ),
    );
  }
}
