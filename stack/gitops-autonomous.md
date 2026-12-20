# Autonomous GitOps & Multi-Agent Delivery

Workflow distilled from [bio-coach](https://github.com/vladyslawwww/bio-coach) for coordinating multiple coding agents (across different model families) cleanly via GitHub Issues and PRs.

## Two-Track Branching Model

| Branch | Role | Merge Gate |
| :--- | :--- | :--- |
| `main` | Stable, always-releasable branch | Reviewed Release PR from `develop` (or `hotfix/*`), full verification pyramid green |
| `develop` | Rolling integration / soak branch | Feature/slice PRs with passing CI, PR Guard, and Context Budget checks |
| `feat/issue-<N>-<slug>` | Multi-slice feature integration branch | Merges to `develop` after all child slices pass cross-model review + UAT |
| `slice/issue-<M>-<slug>` | Short-lived vertical-slice branch | Merges after CI + AC proof + adversarial cross-model review; deleted after merge |

Direct pushes and force-pushes to `main` and `develop` are blocked mechanically.

## Multi-Agent Coordination Primitives

### 1. Shared-Memory Issue Handoffs (`<!-- AGENT-HANDOFF -->`)
Before ending a session or handing off an unfinished issue, an agent posts a structured, machine-readable `<!-- AGENT-HANDOFF -->` comment on the GitHub Issue containing:
- Branch name & latest commit SHA
- Completed ACs vs. remaining ACs
- Exact verification commands run & current status
- Next concrete step for the next agent (even a smaller model) to resume with zero lost context

### 2. Zero-Trust Cross-Model Review (`review-slice`)
- The reviewer runs on a **different model family** from the implementer in a fresh context window.
- Ignores PR prose claims and inspects only the git diff, tests, acceptance criteria, and independent local check runs.

### 3. Signed Agent Commits
Every commit follows Conventional Commits (`<=72` char subject, no decorative emojis), links its originating issue (`Refs #N` / `Closes #N`), and includes transparent provenance trailers:

```text
feat(documents): guard pypdfium2 rendering with explicit lock

Refs #42
Agent-Model: <model-id>
Agent-Harness: <harness-name>
```

### 4. Harness Friction Log (`course-correct` + `harness-feedback`)
Treat scripts, hooks, skills, and CI as a first-class product. Whenever an agent hits friction or gets corrected by the owner, log it in `.agents/harness/friction-log.tsv` and promote recurring issues down into Layer 1/2 mechanical checks.
