import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_bottom_sheet.dart';
import 'package:zap/features/profile/widgets/profile_device_card.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';

class AllDevicesSheet extends StatelessWidget {
  const AllDevicesSheet({
    super.key,
    required this.devices,
    required this.deviceService,
    required this.onRemove,
  });

  final List<DeviceModel> devices;
  final DeviceService deviceService;
  final Future<void> Function(BuildContext, DeviceService, String, String) onRemove;

  static Future<void> show(
    BuildContext context,
    List<DeviceModel> devices,
    DeviceService deviceService,
    Future<void> Function(BuildContext, DeviceService, String, String) onRemove,
  ) {
    return ZapBottomSheet.show<void>(
      context: context,
      title: 'Linked Devices',
      child: AllDevicesSheet(
        devices: devices,
        deviceService: deviceService,
        onRemove: onRemove,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: ZapTokens.space8),
        for (final device in devices) ...[
          ProfileDeviceCard(
            name: device.name,
            os: device.os,
            active: device.isRecentlyActive,
            onRemove: () => onRemove(
              context,
              deviceService,
              device.id,
              device.name,
            ),
          ),
          const SizedBox(height: ZapTokens.space12),
        ],
      ],
    );
  }
}
