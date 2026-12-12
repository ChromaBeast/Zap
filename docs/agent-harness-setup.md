# Shared agent guidance across harnesses

`AGENTS.md` owns project rules. `docs/agent-task-map.md` is read on demand;
do not add it or architecture documents to unconditional import lists.

| Harness | Project entry |
| --- | --- |
| Codex | Root `AGENTS.md` |
| OpenCode | Root `AGENTS.md`; no additional instructions configuration needed |
| Claude Code | `CLAUDE.md` imports `AGENTS.md` using its native import syntax |
| Antigravity (current) | Root `AGENTS.md` |
| Antigravity (legacy workspace rules) | `.agent/rules/project-guide.md` points to `AGENTS.md` |
| Gemini-compatible harnesses | `GEMINI.md` tells the agent to read `AGENTS.md` |
| Cursor | `.cursor/rules/project-guide.mdc` tells the agent to read `AGENTS.md` |
| GitHub Copilot | `.github/copilot-instructions.md` points to `AGENTS.md` |
| Other harnesses | Configure their project instruction entry to read `AGENTS.md` |

No single filename is automatically loaded by every harness/version. Adapters
use explicit read instructions where native imports differ. Confirm discovery
in the harness's context/rules view or ask which project instructions loaded.
Open the repository root as the workspace. Existing sessions may require a
new session or reload to pick up changed instructions.

## Maintenance and practical verification

- Edit shared rules only in `AGENTS.md`. Keep adapters tiny.
- Keep the task map accurate when moving entry points; do not build a second
  per-file inventory or automatically append session transcripts.
- Ignore files and read restrictions differ between harnesses. The shared
  exclusions are a behavioral fallback, not a filesystem security boundary.
- To check adoption, give a small feature fix with a named path. The agent
  should inspect the entry/test and concrete dependencies, not inventory `lib/`.
- Review global instructions and enabled skills in each harness separately;
  repository guidance cannot remove globally injected context. Do not delete
  skills merely because they were unused in one task.
- Existing explorer agents are optional. They reduce parent context, but do
  not eliminate the investigation's total token cost.

## Official discovery references

- [Codex project guidance](https://learn.chatgpt.com/docs/agent-configuration/agents-md)
- [Claude imports and memory](https://code.claude.com/docs/en/memory)
- [OpenCode rules and lazy references](https://opencode.ai/docs/rules/)
- [Antigravity rules and directory discovery](https://www.antigravity.google/docs/rules/)

## Handoff template

Use only for work continuing in another session or harness. Save a short
task-specific note, not a global accumulating memory file. Exclude secrets,
logs, source dumps and speculative repository summaries.

- Goal and done condition:
- Current branch/workspace and unrelated edits to preserve:
- Files/symbols investigated and key findings (paths/lines):
- Changes made:
- Checks run and results; checks still required:
- Unresolved question or blocker:
- Next concrete step:

Recheck current files and Git state before relying on an old handoff. Delete
the note when its task ends; do not load other tasks' handoffs.
