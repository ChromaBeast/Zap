# Zap locator -> Riverpod migration

`Zap.put/lazyPut/find/maybeFind` (`lib/shared/state/zap.dart`) is the legacy
service locator; 439 call sites in 182 files at the time of the ratchet.
Riverpod providers live in `lib/app/providers/`.

## Rules
- New code must not add `Zap.*` call sites. `scripts/check_zap_locator_usage.dart`
  runs in CI and fails if any file's count rises or a new file uses the locator.
- When you remove call sites, run
  `dart run scripts/check_zap_locator_usage.dart --update` and commit the
  lowered `scripts/zap_locator_baseline.json`.

## Order (one PR per slice)
1. Leaf services with no dependents: analytics, locale, storage, onboarding.
2. Firebase and device services.
3. Transfer services (largest and riskiest; follow `maintainability_guardrails.md`).

## Per-slice recipe
1. Add a provider next to the existing ones (`core_providers.dart` style).
2. Replace `Zap.find<T>()` in widgets with `ref.watch/read(provider)`; in
   non-widget code pass the dependency through the constructor.
3. During transition keep one registration line that exposes the provider's
   instance to remaining `Zap.find` callers, so slices stay independent.
4. Tests override the provider instead of using `Zap.testMode`.
