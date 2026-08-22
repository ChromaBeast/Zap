# CLAUDE.md

@AGENTS.md

## Claude Code specifics

Everything above applies. These are the Claude-Code-only additions.

- **Shell is PowerShell on Windows.** `&&` does not work — use `;` for
  sequential commands and `cmd1; if ($?) { cmd2 }` when the second depends on
  the first. Filter with `Select-String`, not `grep`.
- **Delegate exploration to the `zap-explorer` subagent** (`.claude/agents/`)
  rather than searching from the main conversation. It knows this repo's layout,
  runs on a cheaper model, and reports back a summary — the files it reads never
  enter this context window.
- **`/verify`** runs the CI checks with output filtered to failures only. Use it
  instead of piping `flutter analyze` into a file.
- Read/search exclusions live in `.claude/settings.json` under
  `permissions.deny`. That key is the supported replacement for the deprecated
  `ignorePatterns`, and it removes matching files from search results as well as
  blocking reads.
- Prefer plan mode for changes under
  `lib/features/transfers/shared/services/networking/`. The WebRTC and nearby
  crypto paths are load-bearing and expensive to get wrong.
