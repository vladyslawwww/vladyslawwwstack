#!/usr/bin/env bash
# Deterministic Unslop & Commit-Signature Linter (adapted from vladyslawwww/bio-coach).
# Usage:
#   ./scripts/unslop-check.sh --repo
#   ./scripts/unslop-check.sh --commit-msg <path-to-commit-msg-file>
#   ./scripts/unslop-check.sh --text        (reads plain text on stdin)
set -euo pipefail

mode="${1:---repo}"
target_file="${2:-}"

python3 - "$mode" "$target_file" <<'PY'
from __future__ import annotations
import os
import re
import sys

mode = sys.argv[1]
target_file = sys.argv[2]

SLOP_PATTERNS = [
    (r"\u2014", "em-dash (use a period, comma, or hyphen instead)"),
    (r"\u2013", "en-dash (use a hyphen or words instead)"),
    (r"[\u201c\u201d\u2018\u2019]", "curly quote (use straight quotes)"),
    (r"\b(delve|pivotal|tapestry|vibrant|breathtaking|groundbreaking|nestled|indelible)\b", "AI buzzword"),
    (r"\b(testament to|evolving landscape|setting the stage for|deeply rooted)\b", "significance inflation"),
    (r"\b(serves as|stands as|boasts)\b", "copula avoidance (use 'is' or 'has')"),
    (r"\b(utilize|utilizes|utilized|utilizing|leverage|leverages|leveraged|leveraging)\b", "inflated verb (use 'use')"),
    (r"\b(in order to|due to the fact that|it is important to note)\b", "filler phrase"),
    (r"\b(I hope this helps|Certainly!|Of course!|Great question!)\b", "chatbot artifact"),
    (r"\bit(?:'s| is) not just\b", "negative parallelism ('It is not just X, it is Y')"),
]

EMOJI_HEADING_RE = re.compile(r"^\s*#{1,6}\s+.*[\U0001F300-\U0001FAFF\u2600-\u27BF]")

def scan_text(path: str, text: str, check_headings: bool = True) -> list[str]:
    issues: list[str] = []
    in_code_block = False
    for lineno, raw_line in enumerate(text.splitlines(), start=1):
        stripped = raw_line.strip()
        if stripped.startswith("```"):
            in_code_block = not in_code_block
            continue
        if in_code_block:
            continue
        if check_headings and EMOJI_HEADING_RE.search(raw_line):
            issues.append(f"{path}:{lineno}: decorative emoji in heading")
        for pattern, label in SLOP_PATTERNS:
            if re.search(pattern, raw_line, flags=re.IGNORECASE):
                issues.append(f"{path}:{lineno}: unslop violation ({label})")
    return issues

errors: list[str] = []

if mode == "--text":
    errors.extend(scan_text("stdin", sys.stdin.read(), check_headings=False))
elif mode == "--commit-msg":
    if not target_file or not os.path.exists(target_file):
        sys.stderr.write("ERROR: --commit-msg requires a valid file path\n")
        sys.exit(1)
    with open(target_file, "r", encoding="utf-8") as fh:
        lines = [l for l in fh.read().splitlines() if not l.lstrip().startswith("#")]
    full_msg = "\n".join(lines)
    if not lines or not lines[0].strip():
        errors.append("Commit message cannot be empty.")
    else:
        subject = lines[0].strip()
        if len(subject) > 72:
            errors.append(f"Commit subject exceeds 72 chars ({len(subject)}): {subject}")
        if re.search(r"[\U0001F300-\U0001FAFF\u2600-\u27BF]", subject):
            errors.append("Commit subject must not contain decorative emojis.")
        errors.extend(scan_text(target_file, full_msg, check_headings=False))
elif mode == "--repo":
    skip_paths = {
        "scripts/unslop-check.sh",
        "skills/unslop/SKILL.md",
    }
    for root, dirs, files in os.walk("."):
        dirs[:] = [d for d in dirs if d not in {".git", "node_modules", ".venv", "__pycache__", ".build", "dist"}]
        for fname in sorted(files):
            rel = os.path.normpath(os.path.join(root, fname))
            if rel in skip_paths:
                continue
            if fname.endswith(".md"):
                with open(rel, "r", encoding="utf-8") as fh:
                    errors.extend(scan_text(rel, fh.read(), check_headings=True))
else:
    sys.stderr.write(f"Unknown mode: {mode}\n")
    sys.exit(1)

if errors:
    for err in errors:
        sys.stderr.write(f"UNSLOP ERROR: {err}\n")
    sys.stderr.write(f"Unslop check failed with {len(errors)} violation(s).\n")
    sys.exit(1)

print("Unslop check passed (0 violations).")
PY
