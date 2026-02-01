import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:nsd/nsd.dart' as nsd;
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';

class NearbyDeviceItem extends StatelessWidget {
  final nsd.Service service;
  final VoidCallback? onDownload;

  const NearbyDeviceItem({
    super.key,
    required this.service,
    this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final fileName = service.txt?['file'] != null
        ? utf8.decode(service.txt!['file']!)
        : null;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.devices, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  service.name ?? 'Unknown Device',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  fileName != null ? 'Sharing: $fileName' : 'Online',
                  style: TextStyle(
                    fontSize: 12,
                    color: fileName != null
                        ? AppTheme.primaryColor
                        : AppTheme.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (fileName != null)
            IconButton(
              icon: const Icon(Icons.download_rounded,
                  color: AppTheme.primaryColor),
              onPressed: onDownload,
            ),
        ],
      ),
    );
  }
}
