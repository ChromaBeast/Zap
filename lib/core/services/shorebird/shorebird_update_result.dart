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

  factory ShorebirdUpdateResult.unavailable() => const ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.unavailable,
        message: 'Updates are unavailable in this build.',
        detail: 'Use a Shorebird release build to test in-app updates.',
      );

  factory ShorebirdUpdateResult.upToDate() => const ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.upToDate,
        message: 'App is already up to date.',
      );

  factory ShorebirdUpdateResult.updateAvailable() =>
      const ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.updateAvailable,
        message: 'Update available.',
        detail:
            'Patch size and download progress are not exposed by Shorebird yet.',
      );

  factory ShorebirdUpdateResult.updateInstalled({int? nextPatchVersion}) =>
      ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.updateInstalled,
        message: 'Update downloaded successfully.',
        detail: nextPatchVersion != null && nextPatchVersion > 0
            ? 'Patch $nextPatchVersion is ready and will be applied after restart.'
            : 'Restart the app to apply the downloaded patch.',
      );

  factory ShorebirdUpdateResult.restartRequired({int? nextPatchVersion}) =>
      ShorebirdUpdateResult._(
        outcome: ShorebirdUpdateOutcome.restartRequired,
        message: 'A downloaded update is waiting to be applied.',
        detail: nextPatchVersion != null && nextPatchVersion > 0
            ? 'Patch $nextPatchVersion is ready. Restart the app to finish updating.'
            : 'Restart the app to finish updating.',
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
