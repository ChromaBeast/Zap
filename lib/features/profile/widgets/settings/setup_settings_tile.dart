import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/profile/services/setup_checklist_status.dart';
import 'package:zap/shared/services/system/permission/service/permission_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// The setup-checklist row with its progress, in the Account & help group.
class SetupSettingsTile extends StatefulWidget {
  const SetupSettingsTile({super.key});

  @override
  State<SetupSettingsTile> createState() => _SetupSettingsTileState();
}

class _SetupSettingsTileState extends State<SetupSettingsTile> {
  final PermissionService _permissions = Zap.find<PermissionService>();
  int _completeSteps = 0;
  int _totalSteps = 1;

  @override
  void initState() {
    super.initState();
    _checkProgress();
  }

  Future<void> _checkProgress() async {
    final status = await SetupChecklistStatus.load(_permissions);
    if (mounted) {
      setState(() {
        _completeSteps = status.done;
        _totalSteps = status.total;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppSettingsTile(
      icon: LucideIcons.list_checks,
      title: AppCopy.text('ui65f50b6b'),
      subtitle: AppCopy.text('uia2e83a6c'),
      // A static count reads as status; a tiny partial ring looked like a
      // spinner that never stopped and had no accessible name.
      trailing: Semantics(
        label: AppCopy.text('ui917dae9', [
          _completeSteps.toString(),
          _totalSteps.toString(),
        ]),
        excludeSemantics: true,
        child: _completeSteps >= _totalSteps
            ? Icon(
                LucideIcons.circle_check,
                size: 20,
                color: AppTokens.successFor(context),
              )
            : Text(
                '$_completeSteps/$_totalSteps',
                style: AppTokens.label.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
      ),
      onTap: () async {
        await context.push(AppRoutes.setupChecklist);
        _checkProgress();
      },
    );
  }
}
