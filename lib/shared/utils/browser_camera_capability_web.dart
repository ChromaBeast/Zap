import 'dart:js_interop_unsafe';
import 'package:web/web.dart' as web;

// Camera APIs require HTTPS (or localhost). Actual permission belongs to the
// scanner so opening settings never triggers a browser permission prompt.
bool get browserCameraAvailable =>
    web.window.isSecureContext &&
    web.window.navigator.has('mediaDevices') &&
    web.window.navigator.mediaDevices.has('getUserMedia');
