# vladyslawwwstack

How I engineer software with AI agents without shipping fragile slop.

I'm **Vladyslav Buriachok** (`vladyslawwww`), a Poland-based Product & Forward-Deployed AI Engineer. This repo documents my actual engineering operating system: default stacks, verification gates, agent workflows, and architectural defaults distilled from building production AI automation platforms (Python / Azure) and local-first Apple software (Swift 6).

---

## Core Premise

**Code generation is no longer the bottleneck. Verification is.**

I run coding agents aggressively—from early chat snippets through Cursor, Aider, Codex, OpenCode, Claude Code, and now multi-harness orchestration with automated jobs. High throughput only stays honest when every rule is pushed out of prose and into deterministic, unbypassable checks.

```text
Layer 3  Prose & Judgment       AGENTS.md, ADRs, skills, fresh-context reviews
Layer 2  Behavioral Proof       pytest / unit / integration, property & mutation tests, eval suites
Layer 1  Mechanical Gates       Strict types, arch/import DAGs, lint/format, SBOM/license, unslop
```

See [stack/trust-pyramid.md](stack/trust-pyramid.md) for the full breakdown.

---

## Default Stacks & Preferences

### 1. Python & Production Applied AI (Primary)
- **Runtime & Packaging:** Python 3.12–3.14, `uv` workspaces (strict `apps/` vs `packages/` boundaries, never circular)
- **Static Gates (Layer 1):** `pyright`, `ruff` (lint + format), `import-linter` (enforced DAG), Trivy vulnerability scan + CycloneDX SBOM, SPDX license gate (MIT / Apache-2.0 / BSD only; no AGPL/SSPL in runtime deps)
- **Testing & Evals (Layer 2):** `pytest`, feedback-grounded evals (real user/business outcomes over LLM-as-a-judge), raw-output run caching so eval iteration never re-burns model spend
- **Data & Contracts:** Pydantic v2 strict schemas, OpenAPI contracts treated as unbreakable caller boundaries, REST/webhooks, SQL (PostgreSQL / SQLite / MS SQL)
- **Cloud & Security:** Azure Durable Functions (Flex Consumption), isolated microVM sandboxes (Azure Container Apps Sandboxes) for model-generated code, 100% Managed Identity (no storage/API keys in app config), Private Endpoints / zero-egress patterns, Bicep IaC, OpenTelemetry / Application Insights
- **Delivery:** Conventional Commits, semantic-release, merge trains, changed-only fast local checks (`uv run dev check --changed`)

Deep dive: [stack/python-ai.md](stack/python-ai.md)

### 2. Applied AI Architecture Principles
1. **Deterministic first, LLM second:** If a workflow repeats, have an agent author and test a deterministic extractor/script once, run it in a zero-egress microVM sandbox (~1 vCPU-s, $0 model cost), and reserve model calls for unknown layouts or edge cases.
2. **Hard invariants beat confidence scores:** Validate every model output against domain math and deterministic rules (checksums, totals, schemas) before downstream systems ever see it. A wrong silent value costs more than a flagged blank.
3. **Separate secrets from generated code:** The process holding credentials never executes model-generated code; the sandbox executing generated code holds zero secrets and zero network egress.
4. **Unit economics as an input, not an afterthought:** Track per-document and per-step token cost from day one. Cache raw runs so dev/eval loops don't burn 80%+ of your budget.
5. **Shadow audit & circuit breakers:** Sample deterministic fast-paths in the background (e.g., 1-in-50) and trip layout/tool breakers automatically when drift or cost spikes occur.

### 3. Native Apple Ecosystem (Personal / Local-First)
- **Stack:** Swift 6 strict concurrency (`-warnings-as-errors`), modular SwiftPM DAG (`Domain -> Analytics / Sync / Persistence / Coach -> Apps`), `xcodegen`, `swiftlint`, `swiftformat`, `lefthook`, seeded property-based + mutation testing.
- **Live reference:** [vladyslawwww/bio-coach](https://github.com/vladyslawwww/bio-coach)

---

## Multi-Harness AI Workflow

My default loop from messy problem to merged production code:

1. **Discovery -> Spec -> Vertical Slices:** Interrogate ambiguity first, write a tight spec, split into small independently verifiable vertical slices with numbered acceptance criteria (`AC-1`, `AC-2`, ...).
2. **RPI (Research -> Plan -> Implement):** Read real code and constraints before planning; plan before touching files; implement in isolated git worktrees.
3. **Fresh-Context Review:** Review diffs with a clean context (or cross-provider model) so implementation blind spots don't leak into review.
4. **Harness Course-Correction:** Every repeated mistake gets encoded at the lowest possible rung of the trust pyramid (lint/type/arch check first, test second, ADR/prose last).

Deep dive: [stack/agent-workflow.md](stack/agent-workflow.md)

---

## Reusable Templates
- [templates/AGENTS.template.md](templates/AGENTS.template.md) — Starter `AGENTS.md` for a verification-first Python `uv` monorepo
- [templates/adr.template.md](templates/adr.template.md) — Concise ADR template (`Decision / Why / Rejected Options / Open Points`)

---

## Links
- Website: [buriachok.com](https://buriachok.com)
- GitHub: [github.com/vladyslawwww](https://github.com/vladyslawwww)
- LinkedIn: [linkedin.com/in/vladyslavburiachok](https://www.linkedin.com/in/vladyslavburiachok/)
- Contact: `vladyslav@buriachok.com`
