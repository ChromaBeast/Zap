import 'package:zap/l10n/app_copy.dart';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'zap_callable_exception.dart';

/// The cloud_functions plugin ships no native implementation for desktop
/// targets, so callable traffic must use the HTTP protocol instead.
const String _zapFunctionsRegion = 'us-central1';
const String _zapFunctionsProjectId = 'zap-by-sheersh';

bool get zapPlatformLacksFunctionsPlugin =>
    !Platform.isAndroid &&
    !Platform.isIOS &&
    (Platform.isWindows || Platform.isLinux || Platform.isMacOS);

/// Gen-1 onCall HTTP protocol: POST {"data": ...} to
/// https://{region}-{project}.cloudfunctions.net/{name} with an optional
/// Bearer ID token; success replies {"result": ...}, failure {"error": ...}.
Future<dynamic> zapCallFunctionViaRest(
  String name,
  Map<String, Object?>? data,
) async {
  final user = FirebaseAuth.instance.currentUser;
  final token = user == null ? null : await user.getIdToken();

  final uri = Uri.parse(
      'https://$_zapFunctionsRegion-$_zapFunctionsProjectId.cloudfunctions.net/$name');
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  try {
    final request = await client.postUrl(uri);
    request.headers.contentType = ContentType.json;
    if (token != null) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
    }
    request.write(jsonEncode(<String, dynamic>{'data': data}));

    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    final Map<String, dynamic> decoded = body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(body) as Map<String, dynamic>;

    if (response.statusCode != 200 || decoded.containsKey('error')) {
      throw _zapRestErrorFrom(decoded, response.statusCode);
    }
    return decoded['result'];
  } finally {
    client.close(force: true);
  }
}

ZapCallableException _zapRestErrorFrom(
  Map<String, dynamic> decoded,
  int statusCode,
) {
  final error = decoded['error'];
  var code = 'internal';
  var message = AppCopy.text('uib883fc60', [(statusCode).toString()]);
  dynamic details;
  if (error is Map) {
    details = error['details'];
    final status = error['status'];
    if (status is String && status.isNotEmpty) code = status;
    final rawMessage = error['message'];
    if (rawMessage is Map) {
      final nested = rawMessage['message'];
      if (nested != null) message = nested.toString();
    } else if (rawMessage is String && rawMessage.isNotEmpty) {
      message = rawMessage;
    }
  } else if (error is String && error.isNotEmpty) {
    message = error;
  }
  return ZapCallableException(code, message, details);
}
