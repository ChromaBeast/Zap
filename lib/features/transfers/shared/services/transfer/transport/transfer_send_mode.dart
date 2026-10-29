import 'package:zap/l10n/app_copy.dart';

enum TransferSendMode {
  auto,
  local,
  remote;

  String get label => switch (this) {
        auto => AppCopy.text('ui126befb6'),
        local => AppCopy.text('ui301a1bca'),
        remote => AppCopy.text('uiaf34335c'),
      };

  String get description => switch (this) {
        auto => AppCopy.text('uic5f1f3fb'),
        local => AppCopy.text('ui982b5338'),
        remote => AppCopy.text('ui1b5b590f'),
      };
}
