# Python & Production Applied AI Blueprint

Opinionated defaults for building cost-bounded, verifiable AI systems in Python.

## 1. Repository Layout (`uv` Workspace Monorepo)

```text
apps/
  recognition/   # Synchronous deterministic hot path (no LLM calls, strict latency SLA)
  studio/        # Async orchestrations, LLM/VLM extraction, agent harness, management API
packages/
  core/          # Logging, config, telemetry, shared runtime primitives
  documents/     # PDF/OCR parsing, schema contracts, sandbox client, domain invariants
infra/           # Bicep IaC (platform resources + least-privilege Managed Identities)
docs/
  adr/           # Costly-to-reverse architecture decisions
  contracts/     # Caller OpenAPI / JSON Schema contracts (never break silently)
scripts/         # CI gates (SBOM, SPDX license check, unslop, smoke tests)
```

### Mechanical Boundary Rules
- Apps **never** import each other (`import-linter` fails CI).
- Shared packages **never** import app code.
- Each app keeps its own `pyproject.toml`, tests, and changed-only CI deploy path.

## 2. Static, Supply-Chain & License Discipline
- **Typing:** `pyright` (strict on domain models and contracts).
- **Formatting & Linting:** `ruff format` + `ruff check`.
- **Architecture:** `import-linter` enforcing workspace DAG.
- **Dependencies:** `uv.lock` scanned with Trivy + CycloneDX SBOM generated in CI.
- **Permissive licenses only:** Runtime dependencies are restricted to MIT, Apache-2.0, and BSD; copyleft/restrictive licenses (AGPL/SSPL) are blocked by default in CI.
- **PDF rendering lesson learned the hard way:** No AGPL `PyMuPDF` in production. Use **`pypdfium2`** (permissive Apache-2.0/BSD license), **wrapped with explicit thread locks** because PDFium is not thread-safe under concurrent async/threadpool execution.

## 3. Making Probabilistic Models Survive Production
- **Schema contracts first:** Wrap every structured LLM/VLM output in Pydantic v2 schemas plus domain invariant validators (checksums, arithmetic reconciliation, date/currency sanity).
- **Self-healing repair loops:** When deterministic validation fails, feed the exact failing invariant back into a bounded repair pass (strict turn/token/cost caps) instead of silently forwarding corrupt data.
- **MicroVM sandboxing for generated code:** Never `exec()` model-generated code in a host holding secrets or network access. Run generated extractors inside isolated microVM sandboxes (Azure Container Apps Sandboxes) with dedicated kernels, zero outbound network, and zero credentials.
- **Durable async execution:** Use replay-safe Azure Durable Functions (Flex Consumption) for long-running extraction, agent loops, and human-in-the-loop waits (external events raced against timers so waiting costs $0 idle compute).
- **Shadow auditing & circuit breakers:** Sample a fixed fraction (e.g., 1-in-50) of deterministic fast-path outputs against a reference model in the background; trip layout and tool breakers automatically on critical-field regressions or daily spend caps.

## 4. Evaluation & Cost Discipline
- **Never treat legacy model outputs as ground truth.** Anchor benchmarks to real downstream outcomes (booked records > manual corrections).
- **Weight errors by business cost.** A wrong critical field (amount, tax ID) hurts far more than an empty field flagged for manual fill.
- **Cache raw runs.** Save raw model outputs alongside inputs and config so prompt/evaluator/post-processing iteration does not re-pay LLM calls across thousands of test runs.
- **Log per-step spend.** Record token usage and cost at the individual step and document level, not just monthly totals.
