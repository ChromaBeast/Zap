part of 'send_target_picker_sheet.dart';

class _DeviceAvatar extends StatelessWidget {
  const _DeviceAvatar({required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0x1A135BEC),
          child: Icon(
            switch (device.os) {
              'android' => Icons.phone_android_rounded,
              'ios' => Icons.phone_iphone_rounded,
              'windows' => Icons.laptop_windows_rounded,
              'macos' => Icons.laptop_mac_rounded,
              'web' => Icons.language_rounded,
              _ => Icons.devices_other_rounded,
            },
            color: const Color(0xFF135BEC),
          ),
        ),
        Positioned(
          right: 1,
          bottom: 1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color:
                  device.isRecentlyActive ? Colors.green : Get.theme.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: Get.theme.cardColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: Color(0x1A135BEC),
          child: Icon(Icons.person_rounded, color: Color(0xFF135BEC)),
        ),
        Positioned(
          right: 1,
          bottom: 1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color:
                  friend.isOnline.value ? Colors.green : Get.theme.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: Get.theme.cardColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
