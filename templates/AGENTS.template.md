# AGENTS.md  -  Python `uv` Monorepo Starter

> Concise, high-signal agent instructions. Push mechanical rules into tooling; keep only hard invariants and workflow here.

## Non-Negotiable Invariants (In Order)
1. **Data correctness:** Never silently emit unvalidated values into downstream systems. Fail explicitly or route to fallback.
2. **Caller contracts (`docs/contracts/`):** Never break public API schemas without versioning and explicit approval.
3. **Boundary integrity:** Apps in `apps/` never import each other; packages in `packages/` never import `apps/`. Enforced by `import-linter`.
4. **Zero secrets in code or logs:** Use Managed Identity / secret stores; never hardcode keys, tokens, or connection strings.
5. **Unit economics:** Do not increase per-request LLM or compute cost without measuring and calling it out.

## Hard Bans
- No `pip install`  -  use `uv` only (`uv.lock` is source of truth).
- No `# type: ignore` or `# noqa` without an inline reason.
- No silent `except Exception: pass`.
- No unreviewed direct pushes to `main` or `develop`.
- No AGPL/SSPL runtime dependencies without an approved ADR.

## Workflow
1. Read relevant contracts and existing modules before planning.
2. Work in an isolated branch/worktree; keep slices small and independently verifiable.
3. Run fast verification before every commit:
   - `uv run ruff format --check .`
   - `uv run ruff check .`
   - `uv run pyright`
   - `uv run lint-imports`
   - `uv run pytest`
4. Record costly-to-reverse architectural trade-offs in `docs/adr/` using `templates/adr.template.md`.
