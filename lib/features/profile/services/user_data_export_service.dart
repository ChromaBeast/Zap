import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class UserDataExportService extends GetxService {
  UserDataExportService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;
  final _lastExport = Rxn<Map<String, dynamic>>();

  Map<String, dynamic>? get lastExport => _lastExport.value;

  Future<Map<String, dynamic>> requestExport() async {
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
