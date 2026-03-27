import 'dart:io';

Future<bool> relaunchCurrentApplication() async {
  if (!(Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    return false;
  }

  await Process.start(
    Platform.resolvedExecutable,
    List<String>.from(Platform.executableArguments),
    mode: ProcessStartMode.detached,
  );

  exit(0);
}
