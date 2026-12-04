import 'package:zap/l10n/app_copy.dart';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/features/profile/models/user_data_export_result.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';

class UserDataExportService extends AppResource {
  UserDataExportService({
    FirebaseFunctions? functions,
    Map<String, dynamic> Function()? readLocalPreferences,
  })  : _functions = functions,
        _readLocalPreferences = readLocalPreferences ??
            (() => NotificationPreferencesStore().read().toJson());

  /// Notification settings live only on this device, so the server export
  /// cannot include them; they are added here.
  final Map<String, dynamic> Function() _readLocalPreferences;

  /// Nullable so Windows can run without the cloud_functions plugin; when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final _lastExport = NullableAppSignal<UserDataExportResult>();

  UserDataExportResult? get lastExport => _lastExport.value;

  Future<UserDataExportResult> requestExport() async {
    await ensureCallableAuthReady(requireVerifiedEmail: true);
    final response = await zapInvokeFunction(
        _functions, 'user_data_export_v1', <String, dynamic>{});
    final rawMap = Map<String, dynamic>.from(response as Map);
    try {
      rawMap['notificationPreferences'] = _readLocalPreferences();
    } catch (e) {
      Zap.log('Export left out notification settings: ${e.runtimeType}');
    }
    final result = UserDataExportResult.fromMap(rawMap);
    _lastExport.value = result;
    return result;
  }

  Future<void> downloadLatestExport() async {
    final export = _lastExport.value;
    if (export == null) {
      AppToast.info(AppCopy.text('ui363398db'));
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        text: const JsonEncoder.withIndent('  ').convert(export.raw),
      ),
    );
  }
}
