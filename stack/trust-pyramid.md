# The Verification Trust Pyramid

Inspired by Lauren Tan's inverse trust pyramid (`poteto/pstack`), applied across both Python/Azure production platforms and Swift 6 personal software.

```text
                    +-------------------------------------+
                    |  Layer 3: Prose & Judgment          |
                    |  AGENTS.md, ADRs, skills, reviews   |
                    |  (Lowest compliance — last resort)  |
                    +-------------------------------------+
               +-----------------------------------------------+
               |  Layer 2: Behavioral & Formal Proof           |
               |  Unit/integration tests, property tests,      |
               |  mutation testing, feedback-grounded evals    |
               +-----------------------------------------------+
        +-------------------------------------------------------------+
        |  Layer 1: Compiler, Types, Structure & Static Gates         |
        |  pyright / Swift 6 strict, ruff / SwiftLint, import-linter, |
        |  SBOM / Trivy, SPDX license gate, unslop check, CI hooks    |
        |  (100% deterministic — impossible to bypass)                |
        +-------------------------------------------------------------+
```

## Choosing the Right Rung
Whenever a rule matters, ask: *"Can a machine enforce this with zero human or LLM memory?"*

1. **Layer 1 (Always prefer):** Make invalid states unrepresentable in types (`Pydantic v2`, `pyright`, Swift 6 value types). Enforce architectural DAGs mechanically (`import-linter`, `arch-check`). Enforce formatting, security scanning (`Trivy`), license allowlists, and commit conventions in hooks and CI.
2. **Layer 2 (Prove behavior):** Test public seams and real invariants. Use seeded property-based testing and mutation testing on pure domain/analytics logic so tautological tests fail. For AI systems, maintain repeatable eval sets grounded in real downstream outcomes with raw-run caching.
3. **Layer 3 (Last resort):** Put only genuine judgment calls, product context, and costly-to-reverse trade-offs (ADRs) in prose. Keep instructions concise so context stays sharp.
