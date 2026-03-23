import 'app_restart_stub.dart' if (dart.library.io) 'app_restart_io.dart'
    as impl;

Future<bool> relaunchCurrentApplication() => impl.relaunchCurrentApplication();
