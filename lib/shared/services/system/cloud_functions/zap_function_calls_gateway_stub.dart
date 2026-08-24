/// Web-safe counterpart of zap_function_calls_gateway_io.dart. The plugin path
/// serves web/mobile, so this gateway is never consulted at runtime here.
bool get zapPlatformLacksFunctionsPlugin => false;

Future<dynamic> zapCallFunctionViaRest(
  String name,
  Map<String, Object?>? data,
) async {
  throw UnsupportedError(
      'REST Cloud Function calls are not available on this platform ($name)');
}
