import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    final form = GlobalKey<_EditProfileSheetState>();
    return AppBottomSheet.show<void>(
      context: context,
      title: AppCopy.text('ui6c31e08c'),
      isScrollControlled: true,
      // Pinned under the scrolling form so the keyboard never covers it.
      actions: [_SaveAction(form: form)],
      child: EditProfileSheet(
        key: form,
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

  final List<String> _avatars = const [
    'assets/avatars/avatar_robot.png',
    'assets/avatars/avatar_astronaut.png',
    'assets/avatars/avatar_cat.png',
    'assets/avatars/avatar_gamepad.png',
    'assets/avatars/avatar_rocket.png',
    'assets/avatars/avatar_vr.png',
  ];

  final List<String> _bgColors = AppAvatar.palette.keys.toList();

  Color _colorValue(String bg) => AppAvatar.palette[bg] ?? Colors.grey;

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
      AppToast.error(AppCopy.text('uia2efbfb7'),
          detail: ErrorFeedbackMapper.toastDetail(e));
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
        _AvatarPicker(
          isDark: isDark,
          avatars: _avatars,
          selectedAvatar: _selectedAvatar,
          onSelectedAvatarChanged: (value) =>
              setState(() => _selectedAvatar = value),
          colorValue: _colorValue,
          selectedBg: _selectedBg,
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
        _BackgroundPicker(
          isDark: isDark,
          bgColors: _bgColors,
          colorValue: _colorValue,
          selectedBg: _selectedBg,
          onSelectedBgChanged: (value) => setState(() => _selectedBg = value),
        ),
      ],
    );
  }
}

/// Save, in the sheet's pinned actions row. It reaches the form through
/// [form] and shows its own spinner while the save runs.
class _SaveAction extends StatefulWidget {
  const _SaveAction({required this.form});

  final GlobalKey<_EditProfileSheetState> form;

  @override
  State<_SaveAction> createState() => _SaveActionState();
}

class _SaveActionState extends State<_SaveAction> {
  bool _saving = false;

  Future<void> _onTap() async {
    final form = widget.form.currentState;
    if (form == null) return;
    setState(() => _saving = true);
    await form._save();
    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppCopy.text('ui61efb279'),
      isLoading: _saving,
      fullWidth: true,
      onTap: _onTap,
    );
  }
}

class _AvatarPicker extends StatelessWidget {
  const _AvatarPicker({
    required this.isDark,
    required this.avatars,
    required this.selectedAvatar,
    required this.onSelectedAvatarChanged,
    required this.colorValue,
    required this.selectedBg,
  });

  final bool isDark;
  final List<String> avatars;
  final String selectedAvatar;
  final ValueChanged<String> onSelectedAvatarChanged;
  final Color Function(String) colorValue;
  final String selectedBg;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: avatars.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final avatar = avatars[index];
          final isSelected = selectedAvatar == avatar;

          return _PickerOption(
            selected: isSelected,
            onTap: () => onSelectedAvatarChanged(avatar),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colorValue(selectedBg).withValues(alpha: 0.15),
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
                  LucideIcons.user,
                  color: isDark ? Colors.white70 : Colors.black54,
                  size: 24,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BackgroundPicker extends StatelessWidget {
  const _BackgroundPicker({
    required this.isDark,
    required this.bgColors,
    required this.colorValue,
    required this.selectedBg,
    required this.onSelectedBgChanged,
  });

  final bool isDark;
  final List<String> bgColors;
  final Color Function(String) colorValue;
  final String selectedBg;
  final ValueChanged<String> onSelectedBgChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: bgColors.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final bg = bgColors[index];
          final color = colorValue(bg);
          final isSelected = selectedBg == bg;

          return _PickerOption(
            selected: isSelected,
            onTap: () => onSelectedBgChanged(bg),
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
                      LucideIcons.check,
                      color: Colors.white,
                      size: 20,
                    )
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// One avatar or colour choice: shrinks while pressed and shows a focus ring
/// from the keyboard, like Zap's other pressables.
class _PickerOption extends StatelessWidget {
  const _PickerOption({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: AppPressable(
        onTap: onTap,
        builder: (context,
                {required hovered, required pressed, required focused}) =>
            AnimatedScale(
          scale: pressed ? 0.9 : 1,
          curve: AppMotion.spring,
          duration: M3EMotion.short3,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: focused
                  ? Border.all(color: AppTokens.textFor(context), width: 2)
                  : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
