# Cross-Harness Compatibility & Guardrails

Adapted from my open-source [bio-coach](https://github.com/vladyslawwww/bio-coach) harness architecture so coding agents behave identically across **OpenCode**, **Codex**, **Antigravity**, **Claude Code**, and **T3 Code**.

## Single Canonical Source of Truth

Never maintain five diverging instruction files. Keep one canonical `AGENTS.md` and one `.agents/skills/` directory, then symlink or reference them everywhere else:

| Harness | Instruction Entry | Skills Path | Local Guardrails |
| :--- | :--- | :--- | :--- |
| **Canonical** | `AGENTS.md` + per-package `AGENTS.md` | `.agents/skills/` | `lefthook.yml`, `scripts/check.sh` |
| **Claude Code** | `CLAUDE.md` containing only `@AGENTS.md` | `.claude/skills` -> `../.agents/skills` | `.claude/settings.json` (`PreToolUse`, `PostToolUse`, `Stop`) |
| **OpenCode** | `opencode.json` (`instructions: ["AGENTS.md", ...]`) | `.opencode/skills` -> `../.agents/skills` | `opencode.json` bash/edit deny rules |
| **Codex** | `AGENTS.md` + `.codex/config.toml` | `.codex/skills` -> `../.agents/skills` | `lefthook.yml` + `scripts/check.sh` |
| **Antigravity** | `AGENTS.md` + `.agent/rules/` | `.agent/skills` -> `../.agents/skills` | `lefthook.yml` + `scripts/check.sh` |
| **T3 Code** | `AGENTS.md` | `.agents/skills/` | `lefthook.yml` + native PR/device tools |

## Drift Prevention & Context Budgets

Two automated checks run on every commit and CI job:
1. **`check-agent-config`:** Verifies `CLAUDE.md` equals `@AGENTS.md`, every harness symlink points to `../.agents/skills`, all JSON configs parse cleanly, and every skill folder has valid YAML frontmatter matching its directory name.
2. **`scripts/context-budget.sh`:** Enforces hard byte limits on every always-loaded `AGENTS.md` file via `.agents/context-budget.json`. Moving bulky rules out of prose into Layer 1 linters or `docs/` keeps smaller and faster models sharp instead of pushing them into the attention "Dumb Zone."

## Lifecycle Hooks Outside Model Memory

Do not rely on an agent remembering bans in `AGENTS.md`:
- **PreToolUse hooks / `opencode.json` deny rules:** Block destructive commands (`pkill -f`, `git push --force`, `git commit --no-verify`, `rm -rf /`) and editing generated build artifacts directly (e.g., `.xcodeproj` when using `project.yml`).
- **PostToolUse hooks:** Trigger fast formatting/lint feedback immediately after file edits.
- **Stop hooks & Lefthook (`pre-commit`, `commit-msg`, `pre-push`):** Enforce Conventional Commits, `unslop-check.sh`, context budgets, typechecking, and changed-only tests before code leaves the machine.
