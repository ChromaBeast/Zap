import 'package:zap/l10n/app_copy.dart';
import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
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
    String? Function()? currentUid,
  })  : _functions = functions,
        _currentUid =
            currentUid ?? (() => FirebaseAuth.instance.currentUser?.uid),
        _readLocalPreferences = readLocalPreferences ??
            (() => NotificationPreferencesStore().read().toJson());

  /// Notification settings live only on this device, so the server export
  /// cannot include them; they are added here.
  final Map<String, dynamic> Function() _readLocalPreferences;

  /// Nullable so Windows can run without the cloud_functions plugin; when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final String? Function() _currentUid;
  final _lastExport = NullableAppSignal<UserDataExportResult>();
  String? _lastExportUid;

  /// The last export, for the account that asked for it only. This service
  /// can outlive a session that ends without a sign-out.
  UserDataExportResult? get lastExport {
    final export = _lastExport.value;
    if (export == null) return null;
    return _currentUid() == _lastExportUid ? export : null;
  }

  @visibleForTesting
  void storeExport(UserDataExportResult export, {required String? uid}) {
    _lastExportUid = uid;
    _lastExport.value = export;
  }

  Future<UserDataExportResult> requestExport() async {
    await ensureCallableAuthReady(requireVerifiedEmail: true);
    final uid = _currentUid();
    final response = await zapInvokeFunction(
        _functions, 'user_data_export_v1', <String, dynamic>{});
    final rawMap = Map<String, dynamic>.from(response as Map);
    try {
      rawMap['notificationPreferences'] = _readLocalPreferences();
    } catch (e) {
      Zap.log('Export left out notification settings: ${e.runtimeType}');
    }
    final result = UserDataExportResult.fromMap(rawMap);
    storeExport(result, uid: uid);
    return result;
  }

  Future<void> downloadLatestExport() async {
    final export = lastExport;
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
