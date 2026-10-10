import 'package:zap/l10n/app_copy.dart';

enum ShorebirdUpdateOutcome {
  unavailable,
  upToDate,
  updateAvailable,
  updateInstalled,
  restartRequired,
  error,
}

class ShorebirdUpdateResult {
  const ShorebirdUpdateResult._({
    required this.outcome,
    required this.message,
    this.detail,
  });

  final ShorebirdUpdateOutcome outcome;
  final String message;
  final String? detail;

  bool get requiresRestart =>
      outcome == ShorebirdUpdateOutcome.updateInstalled ||
      outcome == ShorebirdUpdateOutcome.restartRequired;

  factory ShorebirdUpdateResult.unavailable() => ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.unavailable,
        message: AppCopy.text('uiddf203fe'),
        detail: AppCopy.text('ui23ca2c1c'),
      );

  factory ShorebirdUpdateResult.upToDate() => ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.upToDate,
        message: AppCopy.text('uia96577a4'),
      );

  factory ShorebirdUpdateResult.updateAvailable() => ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.updateAvailable,
        message: AppCopy.text('uib37ba663'),
        detail: AppCopy.text('ui2ea337a6'),
      );

  factory ShorebirdUpdateResult.updateInstalled({int? nextPatchVersion}) =>
      ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.updateInstalled,
        message: AppCopy.text('ui429ca228'),
        detail: nextPatchVersion != null && nextPatchVersion > 0
            ? AppCopy.text('ui4f0090fc', [(nextPatchVersion).toString()])
            : AppCopy.text('uia7fb6121'),
      );

  factory ShorebirdUpdateResult.restartRequired({int? nextPatchVersion}) =>
      ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.restartRequired,
        message: AppCopy.text('uibe6379ec'),
        detail: nextPatchVersion != null && nextPatchVersion > 0
            ? AppCopy.text('uidd414563', [(nextPatchVersion).toString()])
            : AppCopy.text('ui2aebbf4'),
      );

  factory ShorebirdUpdateResult.error(
    String message, {
    String? detail,
  }) =>
      ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.error,
        message: message,
        detail: detail,
      );
}
