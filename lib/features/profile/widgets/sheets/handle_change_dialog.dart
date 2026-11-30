import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/widgets/handle_availability_field.dart';
import 'package:zap/shared/state/zap.dart';

class HandleChangeDialog extends StatefulWidget {
  const HandleChangeDialog({super.key, required this.service});

  final AccountHandleService service;

  static Future<String?> show(
    BuildContext context, {
    required AccountHandleService service,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => HandleChangeDialog(service: service),
    );
  }

  @override
  State<HandleChangeDialog> createState() => _HandleChangeDialogState();
}

class _HandleChangeDialogState extends State<HandleChangeDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _available = false;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final user = Zap.find<AuthService>().currentUser;
      final handle = await widget.service.claim(
        handle: _controller.text.trim(),
        displayName: user?.displayName,
      );
      if (mounted) Navigator.of(context).pop(handle);
    } catch (_) {
      if (mounted) {
        setState(() => _available = false);
        AppToast.error(
          AppCopy.text('ui319d40af'),
          detail: AppCopy.text('ui7dbb062c'),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppCopy.text('ui9560812f')),
      content: Form(
        key: _formKey,
        child: SizedBox(
          width: 380,
          child: HandleAvailabilityField(
            controller: _controller,
            service: widget.service,
            onAvailabilityChanged: (available) {
              if (mounted && _available != available) {
                setState(() => _available = available);
              }
            },
          ),
        ),
      ),
      actions: [
        AppButton(
          onTap: _saving ? null : () => Navigator.of(context).pop(),
          label: AppCopy.text('ui35afca3b'),
          variant: AppButtonVariant.ghost,
          size: AppButtonSize.sm,
        ),
        AppButton(
          onTap: _available && !_saving ? _save : null,
          label: AppCopy.text('ui4d2d5d68'),
          isLoading: _saving,
          size: AppButtonSize.sm,
        ),
      ],
    );
  }
}
