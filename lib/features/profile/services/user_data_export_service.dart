import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class UserDataExportService extends AppResource {
  UserDataExportService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;
  final _lastExport = NullableAppSignal<Map<String, dynamic>>();

  Map<String, dynamic>? get lastExport => _lastExport.value;

  Future<Map<String, dynamic>> requestExport() async {
    await ensureCallableAuthReady(requireVerifiedEmail: true);
    final callable = _functions.httpsCallable('user_data_export_v1');
    final response = await callable.call(<String, dynamic>{});
    final raw = Map<String, dynamic>.from(response.data as Map);
    _lastExport.value = raw;
    return raw;
  }

  Future<void> downloadLatestExport() async {
    final export = _lastExport.value;
    if (export == null) {
      AppToast.info('No export generated yet');
      return;
    }
    await SharePlus.instance.share(
      ShareParams(
        text: const JsonEncoder.withIndent('  ').convert(export),
      ),
    );
  }
}
