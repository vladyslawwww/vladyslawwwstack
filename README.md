# vladyslawwwstack

How I engineer software with AI agents without shipping fragile slop.

I'm **Vladyslav Buriachok** (`vladyslawwww`), a Poland-based Product & Forward-Deployed AI Engineer. This repo documents my real engineering operating system: default stacks, verification trust pyramid, cross-harness agent configs, portable skills, runnable guardrail scripts, and GitOps workflows distilled from production Python/Azure AI platforms and my open-source Swift 6 project ([bio-coach](https://github.com/vladyslawwww/bio-coach)).

---

## Core Premise

**Code generation is no longer the bottleneck. Verification is.**

I use coding agents aggressively, from early chat snippets through Cursor, Aider, Codex, OpenCode, Claude Code, and now **T3 Code** (my favorite daily workspace for multi-harness orchestration and automated jobs). High throughput only stays honest when every rule is pushed out of prose and into deterministic, unbypassable checks.

```text
Layer 3  Prose & Judgment       AGENTS.md, ADRs, portable skills, fresh-context reviews
Layer 2  Behavioral Proof       unit, property (shrinking), mutation (>=80% kill), vertical integration, evals
Layer 1  Mechanical Gates       strict types, arch/import DAGs, lint/format, SBOM/SPDX license, unslop, context-budget
```

---

## What Is Inside

### Architecture & Operating System (`stack/`)
- [stack/trust-pyramid.md](stack/trust-pyramid.md) - Lauren Tan-inspired 3-layer inverse trust pyramid pushing constraints down into compiler, lint, arch, and test layers.
- [stack/python-ai.md](stack/python-ai.md) - Production Python 3.12-3.14 (`uv` monorepo), `pyright`/`ruff`/`import-linter`, permissive-only dependencies (`pypdfium2` with explicit thread locks instead of AGPL PyMuPDF), Azure Durable Functions, microVM sandboxes, and eval/cost discipline.
- [stack/cross-harness.md](stack/cross-harness.md) - Single canonical `AGENTS.md` + `.agents/skills/` symlinked across Claude Code, Codex, OpenCode, Antigravity, and T3 Code with automated drift prevention and lifecycle hooks.
- [stack/testing-and-evals.md](stack/testing-and-evals.md) - 5-layer testing discipline (unit, Hypothesis-style seeded property tests, vertical integration, mandatory failing-first regression, >=80% mutation testing) plus feedback-grounded AI evals.
- [stack/gitops-autonomous.md](stack/gitops-autonomous.md) - Two-track GitOps (`develop` soak -> Release PR to `main`), vertical-slice PRs, zero-trust cross-model adversarial review (`review-slice`), `Agent-Model`/`Agent-Harness` commit trailers, `<!-- AGENT-HANDOFF -->` issue checkpoints, and the phone-built **software factory** experiment behind [bio-coach](https://github.com/vladyslawwww/bio-coach).
- [stack/agent-workflow.md](stack/agent-workflow.md) - End-to-end RPI loop (`grill-me -> to-spec -> to-issues -> rpi-research -> rpi-plan -> rpi-implement -> review-slice -> course-correct`).

### Runnable Guardrail Scripts (`scripts/`)
- [scripts/unslop-check.sh](scripts/unslop-check.sh) - Deterministic anti-slop linter for docs, comments, PR bodies, and commit messages (blocks AI buzzwords, decorative heading emojis, oversized subjects, and enforces commit trailers).
- [scripts/context-budget.sh](scripts/context-budget.sh) - Enforces byte-size limits on `AGENTS.md` instruction files so agents stay sharp and avoid context bloat.

### Portable Agent Skills (`skills/`)
Drop-in `.agents/skills/` library extracted from [bio-coach](https://github.com/vladyslawwww/bio-coach) and generalized for any repo:
- **Discovery & Scoping:** `grill-me`, `to-spec`, `to-issues`, `council` (cross-lab blind decision ranking for hard architectural calls)
- **Execution:** `pick-issue`, `rpi-research`, `rpi-plan`, `rpi-implement`, `tdd`, `handoff-issue`
- **Verification & Learning:** `review-slice` (zero-trust cross-model review), `course-correct`, `harness-feedback`, `record-adr`, `unslop`

### Reusable Starter Templates (`templates/`)
- [templates/AGENTS.template.md](templates/AGENTS.template.md) - Starter `AGENTS.md` for a verification-first Python `uv` monorepo
- [templates/adr.template.md](templates/adr.template.md) - Concise ADR format (`Decision / Why / Rejected Options / Open Points`)
- [templates/claude-settings.template.json](templates/claude-settings.template.json) - Claude Code `PreToolUse` / `PostToolUse` / `Stop` hook config
- [templates/opencode.template.json](templates/opencode.template.json) - OpenCode instructions + bash/edit deny guardrails
- [templates/lefthook.template.yml](templates/lefthook.template.yml) - Deterministic local `pre-commit`, `commit-msg`, and `pre-push` hooks

---

## Links
- Website: [buriachok.com](https://buriachok.com)
- GitHub: [github.com/vladyslawwww](https://github.com/vladyslawwww)
- Open-source Swift 6 reference: [github.com/vladyslawwww/bio-coach](https://github.com/vladyslawwww/bio-coach)
- LinkedIn: [linkedin.com/in/vladyslavburiachok](https://www.linkedin.com/in/vladyslavburiachok/)
- Contact: `vladyslav@buriachok.com`
