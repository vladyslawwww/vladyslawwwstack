# AI-Native Engineering Workflow

How I structure work across coding agents so high velocity compounds quality instead of tech debt.

## Tooling Evolution
Chat snippets -> Cursor -> Aider -> Codex -> OpenCode -> Claude Code -> **T3 Code** (my primary daily harness for multi-model orchestration, isolated worktrees, cross-provider reviews, and automated AI jobs).

## The Execution Loop

### 1. Interrogate Before Coding
- Clarify business constraints, failure modes, and non-goals upfront (`grill-me` -> tight spec).
- Split larger builds into small, vertical slices with explicit acceptance criteria (`AC-1`, `AC-2`, ...). Every slice must leave the branch green and deployable.

### 2. Research -> Plan -> Implement (RPI)
- **Research:** Inspect the real codebase, contracts, and runtime behavior first. Never guess file paths, APIs, or schemas.
- **Plan:** Write a concrete, minimal change plan. Subtract or simplify before adding abstractions.
- **Implement:** Execute inside an isolated git worktree (`git worktree` / managed workspace) so parallel tasks never collide.

### 3. Verify Mechanically, Review Fresh
- Run fast changed-only checks locally on every edit (`format -> lint -> typecheck -> arch -> unit tests`).
- Run full suite + integration/property/mutation/SBOM gates before merge.
- Review meaningful diffs in a **fresh context** (or different model family) to catch blind spots the implementing session rationalized away.

### 4. Course-Correct Into the Harness
When an agent (or human) makes a repeatable mistake:
1. Diagnose the root cause - don't just patch the symptom.
2. Encode a permanent guardrail at the **lowest possible layer** (compiler/type/lint/arch check -> automated test -> ADR/prose only if mechanical enforcement is impossible).
3. Keep `AGENTS.md` short, crisp, and high-signal so agents don't drown in stale prose.

## Anti-Slop Rules (Code & Writing)
- No speculative abstractions for hypothetical future requirements.
- No tautological tests that mock away the thing they claim to verify.
- No silent exception swallowing (`except Exception: pass` / silent `try?`).
- Commit messages and docs explain **why**, not a bloated play-by-play of **what**.
