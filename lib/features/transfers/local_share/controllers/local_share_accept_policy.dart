import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';

/// How an incoming same-account local offer is handled.
enum LocalIncomingRoute {
  /// Automation rule (e.g. trusted sender and folder) accepts it.
  autoPlan,

  /// "Auto-accept from my own devices" accepts it.
  autoSameAccount,

  /// Quick-accept applies the default folder without asking.
  quick,

  /// The accept dialog is shown.
  prompt,
}

/// Pure routing for local offers. Risky extensions and large offers always
/// get the prompt, whatever the auto-accept settings say.
class LocalShareAcceptPolicy {
  const LocalShareAcceptPolicy._();

  /// [relativePath] is announced apart from [fileName] and can name a
  /// different file, so both have to be safe.
  static LocalIncomingRoute route({
    required String fileName,
    required int size,
    required bool autoPlanAccepts,
    required bool autoAcceptSameAccount,
    required bool quickAccept,
    required bool roomForAutoAccept,
    String? relativePath,
  }) {
    final safe = AutoAcceptGuard.canAutoAccept(
          fileNames: [fileName],
          totalBytes: size,
        ) &&
        !AutoAcceptGuard.isRiskyFileName(relativePath ?? '');
    if (!safe) return LocalIncomingRoute.prompt;
    if (roomForAutoAccept && autoPlanAccepts) {
      return LocalIncomingRoute.autoPlan;
    }
    if (roomForAutoAccept && autoAcceptSameAccount) {
      return LocalIncomingRoute.autoSameAccount;
    }
    if (quickAccept) return LocalIncomingRoute.quick;
    return LocalIncomingRoute.prompt;
  }
}
