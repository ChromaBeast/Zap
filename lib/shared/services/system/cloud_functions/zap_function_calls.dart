import 'package:cloud_functions/cloud_functions.dart';

import 'zap_callable_exception.dart';
import 'zap_function_calls_gateway_io.dart'
    if (dart.library.js_interop) 'zap_function_calls_gateway_stub.dart'
    as gateway;

export 'zap_callable_exception.dart';

/// Invokes a Cloud Function through the plugin when one was injected (tests,
/// background isolates), otherwise picks plugin-vs-REST per platform.
///
/// Returns the decoded payload directly (what `HttpsCallableResult.data`
/// would give), so migrated call sites read identically to before.
Future<dynamic> zapInvokeFunction(
  FirebaseFunctions? injected,
  String name,
  Map<String, Object?>? data,
) async {
  if (injected == null && gateway.zapPlatformLacksFunctionsPlugin) {
    return gateway.zapCallFunctionViaRest(name, data);
  }
  try {
    final callable =
        (injected ?? FirebaseFunctions.instance).httpsCallable(name);
    final result = await callable.call(data);
    return result.data;
  } on FirebaseFunctionsException catch (error) {
    throw ZapCallableException.from(error);
  }
}
