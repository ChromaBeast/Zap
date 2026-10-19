import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';

import 'zap_function_calls_response.dart';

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
    return await (() async {
      final request = await client.postUrl(uri);
      request.headers.contentType = ContentType.json;
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.write(jsonEncode(<String, dynamic>{'data': data}));

      final response = await request.close();
      final bytes = <int>[];
      await for (final chunk in response) {
        if (bytes.length + chunk.length > 2 * 1024 * 1024) {
          throw const FormatException('Callable response is too large');
        }
        bytes.addAll(chunk);
      }
      return decodeZapCallableResponse(response.statusCode, utf8.decode(bytes));
    })()
        .timeout(const Duration(seconds: 30));
  } finally {
    client.close(force: true);
  }
}
