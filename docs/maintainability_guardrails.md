# Maintainability Guardrails

This repo should optimize for change safety, not just static analyzer green.

## Dependency Direction

- UI widgets should depend on controllers or presenters, not on lower-level networking or persistence details.
- Controllers should depend on feature services and domain models.
- Domain and transfer services should depend on repositories, transport adapters, and storage abstractions.
- Infrastructure code should not depend on UI code.

## Composition Root Rules

- Service registration should live in `lib/app/` bootstrap/provider files or other explicit composition roots.
- Feature code should prefer constructor injection or Riverpod providers over ad hoc `Zap.find` lookups (the locator in `lib/shared/state/zap.dart`; `check_zap_locator_usage.dart` stops its usage from growing).
- If a class needs many `Zap.find` calls, treat that as a refactor signal rather than normal practice.

## Structural Guardrails

- Keep generated files out of metrics and review noise.
- Treat large controllers, deep nesting, and high cyclomatic complexity as design warnings.
- Prefer splitting workflow code into smaller services, use cases, or adapters before the controller grows into a coordination hotspot.

## Current Checks

- `flutter analyze lib`
- `flutter test` (CI runs the bundled form, see `AGENTS.md`)
- `dart run scripts/check_coverage.dart` (coverage threshold)
- `dart run scripts/check_dart_code_size.dart` (80-line members with a
  shrink-only baseline, 600-line files, one public component per file over
  400 lines, `part` files of at least 40 lines)
- `dart run scripts/check_zap_locator_usage.dart` (locator ratchet)
- `dart run scripts/check_empty_catches.dart` (empty-catch ratchet; explain
  intentional swallows in a comment inside the block)
- `npm test` in `functions/social_nudge`
- pull request CI under `.github/workflows/pr_checks.yml`

## Notes

- The current guardrails rely on analyzer rules, code review, and targeted tests. If stricter metrics are added later, they need to be compatible with the existing dependency graph before they are enforced in CI.
- If a feature starts exceeding readable size or complexity bounds, split the workflow first and only add exceptions with a clear reason.

## Zap locator -> Riverpod migration

`Zap.put/lazyPut/find/maybeFind` (`lib/shared/state/zap.dart`) is the legacy
service locator. Status on 2026-12-12: in progress, 401 call sites in 174
files (`scripts/zap_locator_baseline.json`; started at 439 sites in 182 files).
Riverpod providers live in `lib/app/providers/` (`core_providers.dart`,
`feature_providers.dart`, `session_providers.dart`). Background isolate setup
(`lib/app/background/background_transfer_main.dart`) and `lib/app/bindings/`
still register through `Zap.put`.

- New code must not add `Zap.*` call sites; `check_zap_locator_usage.dart`
  fails CI if a file's count rises or a new file uses the locator.
- After removing call sites run
  `dart run scripts/check_zap_locator_usage.dart --update` and commit the
  lowered baseline.
- Order, one PR per slice: leaf services (analytics, locale, storage,
  onboarding) -> Firebase/device services -> transfer services (largest, riskiest).
- Recipe: add a provider next to the existing ones; replace `Zap.find<T>()` in
  widgets with `ref.watch/read`, pass dependencies via constructor elsewhere;
  during transition keep one registration line exposing the provider's
  instance to remaining `Zap.find` callers; tests override the provider
  instead of using `Zap.testMode`.

## Adaptive/desktop layout rules

Checked 2026-12-12 against `lib/features/app_shell/widgets/main_screen_navigation.dart`
and `appExpandedWidth` in `lib/shared/widgets/surfaces/responsive_content.dart`.

- macOS and Windows share the Flutter page layouts. `MainScreenNavigation`
  shows a sidebar at widths of 600 logical px or more; below that all
  destinations stay in the bottom navigation. Tablet/mobile keep the 1100 px
  rail breakpoint.
- The sidebar has an accessible expand/collapse button, tooltips when
  collapsed, request/transfer badges and keyboard-operable quick actions. Its
  state is stored under `desktop_sidebar_expanded`. Resizing and toggling
  must preserve the page subtree.
- Pages receive the width beside the sidebar; Home uses its inner constraints
  for split panes. Standalone forms, file details, notifications and account
  data have readable maximum widths. Empty states and onboarding scroll in
  short windows; the file-selection footer sizes to content.
- System text scaling stays enabled for content and actions; decorative
  onboarding previews do not scale their miniature labels.
- Verification: the desktop widget matrix covers both platform settings at
  700x520, 900x600, 1280x720 and 1920x1080 with normal and 150% text. Run:
  `flutter test test/features/app_shell/main_screen_navigation_test.dart`,
  `.../app_shell/screens/main_screen_rendering_test.dart`,
  `test/features/auth/screens/auth_screens_rendering_test.dart`,
  `test/features/profile/settings_screen_test.dart`. Also inspect a native Mac
  window at wide and minimum size in both sidebar states. Native Windows
  window-manager/DPI behavior needs a Windows host.
