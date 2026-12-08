# Maintainability Guardrails

This repo should optimize for change safety, not just static analyzer green.

## Dependency Direction

- UI widgets should depend on controllers or presenters, not on lower-level networking or persistence details.
- Controllers should depend on feature services and domain models.
- Domain and transfer services should depend on repositories, transport adapters, and storage abstractions.
- Infrastructure code should not depend on UI code.

## Composition Root Rules

- `Get.put`, `Get.lazyPut`, and other service registration should live in binding files or other explicit composition roots.
- Feature code should prefer constructor injection over ad hoc service lookup.
- If a class needs many `Get.find` calls, treat that as a refactor signal rather than normal practice.

## Structural Guardrails

- Keep generated files out of metrics and review noise.
- Treat large controllers, deep nesting, and high cyclomatic complexity as design warnings.
- Prefer splitting workflow code into smaller services, use cases, or adapters before the controller grows into a coordination hotspot.

## Current Checks

- `flutter analyze lib`
- `flutter test`
- `dart run scripts/check_dart_code_size.dart` (80-line members with a
  shrink-only baseline, 600-line files, one public component per file over
  400 lines, `part` files of at least 40 lines)
- `dart run scripts/check_zap_locator_usage.dart` (locator ratchet)
- `dart run scripts/check_empty_catches.dart` (empty-catch ratchet; explain
  intentional swallows in a comment inside the block)
- focused module tests for `functions/social_nudge`
- pull request CI under `.github/workflows/pr_checks.yml`

## Notes

- The current guardrails rely on analyzer rules, code review, and targeted tests. If stricter metrics are added later, they need to be compatible with the existing dependency graph before they are enforced in CI.
- If a feature starts exceeding readable size or complexity bounds, split the workflow first and only add exceptions with a clear reason.
