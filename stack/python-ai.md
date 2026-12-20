# Python & Production Applied AI Blueprint

Opinionated defaults for building cost-bounded, verifiable AI systems in Python.

## 1. Repository Layout (`uv` Workspace Monorepo)

```text
apps/
  recognition/   # Synchronous deterministic hot path (no LLM calls, strict latency SLA)
  studio/        # Async orchestrations, LLM/VLM extraction, agent harness, management API
packages/
  core/          # Logging, config, telemetry, shared runtime primitives
  documents/     # Parsing, schema contracts, sandbox client, invariants
infra/           # Bicep IaC (platform resources + least-privilege Managed Identities)
docs/
  adr/           # Costly-to-reverse architecture decisions
  contracts/     # Caller OpenAPI / JSON Schema contracts (never break silently)
scripts/         # CI gates (SBOM, license check, smoke tests)
```

### Mechanical Boundary Rules
- Apps **never** import each other (`import-linter` fails CI).
- Shared packages **never** import app code.
- Each app keeps its own `pyproject.toml`, tests, and changed-only CI deploy path.

## 2. Static & Supply-Chain Gates
- **Typing:** `pyright` (strict on domain models and contracts).
- **Formatting & Linting:** `ruff format` + `ruff check`.
- **Architecture:** `import-linter` enforcing workspace DAG.
- **Dependencies:** `uv.lock` scanned with Trivy + CycloneDX SBOM generated in CI.
- **Licensing:** Runtime dependencies restricted to permissive licenses (MIT, Apache-2.0, BSD); copyleft/restrictive licenses (AGPL/SSPL) require an explicit ADR and are blocked by default.

## 3. Making Probabilistic Models Survive Production
- **Schema contracts first:** Wrap every structured LLM/VLM output in Pydantic v2 schemas plus domain invariant validators (checksums, arithmetic reconciliation, date/currency sanity).
- **Self-healing repair loops:** When deterministic validation fails, feed the exact failing invariant back into a bounded repair pass (strict turn/token/cost caps) instead of silently forwarding corrupt data.
- **MicroVM sandboxing for generated code:** Never `exec()` model-generated code in a host holding secrets or network access. Run generated extractors inside isolated microVM sandboxes with zero outbound network and zero credentials.
- **Durable async execution:** Use replay-safe durable orchestrations for long-running extraction, agent loops, and human-in-the-loop waits (external events raced against timers so waiting costs $0 on serverless Flex Consumption).
- **Shadow auditing & breakers:** Sample a fixed fraction (e.g., 1-in-50) of deterministic fast-path outputs against a reference model in the background; degrade automatically if critical-field regressions or daily spend caps trip.

## 4. Evaluation & Cost Discipline
- **Never treat legacy model outputs as ground truth.** Anchor benchmarks to real downstream outcomes (e.g., human-verified / booked records > corrected records).
- **Weight errors by business cost.** A wrong critical field (amount, tax ID) hurts far more than an empty field flagged for manual fill.
- **Cache raw runs.** Save raw model outputs alongside inputs and config so prompt/evaluator/post-processing iteration doesn't re-pay LLM calls across thousands of test runs.
- **Log per-step spend.** Record token usage and cost at the individual step and document level, not just monthly invoice totals.
