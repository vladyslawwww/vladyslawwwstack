# Testing Pyramid & AI Evaluation Discipline

Distilled from [bio-coach](https://github.com/vladyslawwww/bio-coach) (Swift 6) and production Python AI pipelines.

## Core Testing Rules

1. **Test observable behavior at public seams, not private internals.** Never test tautologies, static copy, or mock-call mirrors.
2. **Test at the lowest layer that catches the bug.** Do not repeat the same domain invariant across unit, integration, and UI suites.
3. **Mock only at true system boundaries** (external APIs, HealthKit, secret stores, LLM providers). Never mock your own pure domain or analytics structs.
4. **Zero flaky waits or wall clocks.** Ban `sleep` loops and uninjected `Date()` / `datetime.now()` inside tests; inject deterministic epoch timestamps. Any disabled test requires a linked issue and explicit reason (`quarantine: #<issue>`).
5. **Vertical slice TDD:** Every slice defines numbered Acceptance Criteria (`AC-1`, `AC-2`, ...). Write one failing test per AC (Red), ship the minimal code to pass it (Green), refactor, and run changed-only checks (`--changed`). Never write an entire horizontal test layer upfront.

## The Five Test Layers

| Layer | Purpose | Example |
| :--- | :--- | :--- |
| **1. Unit** | Domain validation, business rules, math, deduplication, PII redaction | Pure Python/Swift domain modules |
| **2. Property-based (seeded + shrinking)** | Universal invariants across randomized inputs | Score bounds `0..100`, monotonicity, merge idempotency `merge(merge(x)) == merge(x)`, zero PII leakage |
| **3. Vertical Integration** | Multi-module flows without mocking internal packages | `Ingest -> Parse -> Validate -> Store` |
| **4. Failing-First Regression** | Mandatory failing test before fixing any logic, sync, or state bug | Permanent guard next to affected module |
| **5. Mutation Testing** | Mutate operators and boundary checks in pure packages (>=80% kill score) | Kills tautological tests that pass even when logic breaks |

## Production AI Evaluation Rules

- **Ground-truth hierarchy:** Real downstream human outcomes (e.g., accounting-booked values) outrank manual edits; legacy model outputs never count as ground truth.
- **Asymmetric error weighting:** Weight critical fields (tax IDs, totals, financial amounts) harshly; a confidently wrong value costs more than an empty field flagged for review.
- **Raw-run caching:** Persist raw model outputs with input hashes and parameters so evaluator and post-processor changes replay deterministically at $0 inference cost.
