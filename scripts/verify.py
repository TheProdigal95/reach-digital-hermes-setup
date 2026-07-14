#!/usr/bin/env python3
"""Verify that the public launcher is complete and contains no private payload."""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REQUIRED = {"README.md", "install.sh", "scripts/verify.py"}
PRIVATE_REPOS = {
    "TheProdigal95/vault",
    "TheProdigal95/hermes-profile",
    "TheProdigal95/printing-press",
}
SECRET_PATTERNS = {
    "GitHub token": re.compile(r"gh[opusr]_[A-Za-z0-9]{20,}"),
    "Slack token": re.compile(r"xox[baprs]-[A-Za-z0-9-]{10,}"),
    "OpenAI-style key": re.compile(r"\bsk-[A-Za-z0-9_-]{20,}"),
    "ClickUp token": re.compile(r"\bpk_[A-Za-z0-9]{20,}"),
    "AWS access key": re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    "private key": re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
}


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


present = {
    str(path.relative_to(ROOT))
    for path in ROOT.rglob("*")
    if path.is_file() and ".git" not in path.parts
}
missing = REQUIRED - present
if missing:
    fail(f"missing required files: {sorted(missing)}")

unexpected = present - REQUIRED
if unexpected:
    fail(f"unexpected public files: {sorted(unexpected)}")

combined = "\n".join((ROOT / path).read_text(errors="strict") for path in sorted(REQUIRED))
for repo in PRIVATE_REPOS:
    if repo not in combined:
        fail(f"private handoff target not referenced: {repo}")

for label, pattern in SECRET_PATTERNS.items():
    if pattern.search(combined):
        fail(f"detected {label}")

if re.search(r"/Users/[A-Za-z0-9._-]+", combined):
    fail("person-specific macOS path detected")

if "strategist.json" in present or any(part in {"vault", "skills", "config.yaml", ".env"} for path in present for part in Path(path).parts):
    fail("private profile/vault payload detected in public launcher")

print("PASS: public launcher contains only README, installer, and verifier")
print("PASS: all private payload repos are referenced without embedded credentials")
