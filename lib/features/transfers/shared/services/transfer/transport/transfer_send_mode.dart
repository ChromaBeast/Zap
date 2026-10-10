import 'package:zap/l10n/app_copy.dart';

enum TransferSendMode {
  auto,
  local,
  remote;

  String get label => switch (this) {
        auto => AppCopy.text('ui126befb6'),
        local => AppCopy.text('ui28b223a8'),
        remote => AppCopy.text('uida0f373'),
      };

  String get description => switch (this) {
        auto => AppCopy.text('ui96668938'),
        local => AppCopy.text('ui328845a1'),
        remote => AppCopy.text('ui2ea7ce3d'),
      };
}
