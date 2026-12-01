import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/asset_directory.dart';

class EditProfileSheet extends StatefulWidget {
  final String currentName;
  final String? currentPhotoUrl;

  const EditProfileSheet({
    super.key,
    required this.currentName,
    this.currentPhotoUrl,
  });

  static Future<void> show(
      BuildContext context, String currentName, String? currentPhotoUrl) {
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('ui6c31e08c'),
      isScrollControlled: true,
      child: EditProfileSheet(
        currentName: currentName,
        currentPhotoUrl: currentPhotoUrl,
      ),
    );
  }

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late final TextEditingController _nameController;
  String _selectedAvatar = 'assets/avatars/avatar_robot.png';
  String _selectedBg = 'purple';
  bool _isLoading = false;

  final List<String> _avatars = const [
    'assets/avatars/avatar_robot.png',
    'assets/avatars/avatar_astronaut.png',
    'assets/avatars/avatar_cat.png',
    'assets/avatars/avatar_gamepad.png',
    'assets/avatars/avatar_rocket.png',
    'assets/avatars/avatar_vr.png',
  ];

  final List<String> _bgColors = const [
    'purple',
    'blue',
    'green',
    'amber',
    'rose',
    'dark',
  ];

  Color _colorValue(String bg) {
    switch (bg) {
      case 'purple':
        return AppTokens.signalPurple;
      case 'blue':
        return AppTokens.signalBlue;
      case 'green':
        return AppTokens.signalGreen;
      case 'amber':
        return AppTokens.signalAmber;
      case 'rose':
        return AppTokens.signalRose;
      case 'dark':
        return const Color(0xFF374151);
      default:
        return Colors.grey;
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);

    final url = widget.currentPhotoUrl;
    if (url != null && url.startsWith('assets/')) {
      final uri = Uri.tryParse(url);
      if (uri != null) {
        _selectedAvatar = uri.path;
        _selectedBg = uri.queryParameters['bg'] ?? 'purple';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      AppToast.error(AppCopy.text('uic737aba3'));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final authService = Zap.find<AuthService>();
      final newPhotoUrl = '$_selectedAvatar?bg=$_selectedBg';
      await authService.updateProfile(
        displayName: name,
        photoURL: newPhotoUrl,
      );
      AppToast.success(AppCopy.text('ui2247edc5'));
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      AppToast.error(AppCopy.text('uia2efbfb7'), detail: e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: AppAvatar(
            imageUrl: '$_selectedAvatar?bg=$_selectedBg',
            size: 88,
          ),
        ),
        const SizedBox(height: AppTokens.space24),
        AppTextField(
          label: AppCopy.text('ui4e167b8c'),
          controller: _nameController,
          hint: AppCopy.text('uida35da87'),
        ),
        const SizedBox(height: AppTokens.space20),
        Text(
          AppCopy.text('uib4bb78d9'),
          style: AppTokens.bodyMd.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _avatars.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final avatar = _avatars[index];
              final isSelected = _selectedAvatar == avatar;

              return GestureDetector(
                onTap: () => setState(() => _selectedAvatar = avatar),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: _colorValue(_selectedBg).withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTokens.accentFor(context)
                          : AppTokens.subtleBorderFor(context),
                      width: isSelected ? 2.5 : 1,
                    ),
                  ),
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    AssetDirectory.bundledAvatar(avatar),
                    fit: BoxFit.contain,
                    errorBuilder: (context, _, __) => Icon(
                      Icons.face_rounded,
                      color: isDark ? Colors.white70 : Colors.black54,
                      size: 24,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppTokens.space20),
        Text(
          AppCopy.text('ui6e3c0713'),
          style: AppTokens.bodyMd.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _bgColors.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final bg = _bgColors[index];
              final color = _colorValue(bg);
              final isSelected = _selectedBg == bg;

              return GestureDetector(
                onTap: () => setState(() => _selectedBg = bg),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTokens.textFor(context)
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 20,
                        )
                      : null,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppTokens.space32),
        AppButton(
          label: AppCopy.text('ui61efb279'),
          isLoading: _isLoading,
          fullWidth: true,
          onTap: _save,
        ),
        const SizedBox(height: AppTokens.space8),
      ],
    );
  }
}
