#!/usr/bin/env bash
# Enforces always-loaded agent context budgets (adapted from vladyslawwww/bio-coach).
# Prevents AGENTS.md bloat so coding agents stay sharp and avoid context dilution.
set -euo pipefail

BUDGET_FILE="${1:-.agents/context-budget.json}"

python3 - "$BUDGET_FILE" <<'PY'
from __future__ import annotations
import json
import os
import sys

budget_path = sys.argv[1]
if not os.path.isfile(budget_path):
    sys.stderr.write(f"ERROR: budget file not found: {budget_path}\n")
    sys.exit(1)

with open(budget_path, "r", encoding="utf-8") as fh:
    budgets = json.load(fh)["maxBytes"]

errors: list[str] = []
total_bytes = 0

for rel_path, limit in sorted(budgets.items()):
    if not os.path.isfile(rel_path):
        errors.append(f"Missing budgeted instruction file: {rel_path}")
        continue
    size = os.path.getsize(rel_path)
    total_bytes += size
    if size > limit:
        errors.append(
            f"{rel_path} is {size} bytes (budget: {limit} bytes). "
            "Move details to docs/ or encode the rule in a linter/test."
        )

if errors:
    for err in errors:
        sys.stderr.write(f"CONTEXT-BUDGET ERROR: {err}\n")
    sys.exit(1)

print(f"Agent context budget passed ({len(budgets)} files, {total_bytes} total bytes within limits).")
PY
