#!/usr/bin/env python3
# Copyright (c) 2027 Stewart Rogers. Apache License 2.0. See ../LICENSE-CODE.txt.
"""Audit the repository's files. Exit code 1 when anything is found.

Looks at every file git tracks or would add:
  - this repository is public, so no home folder path and no email address;
  - every AsciiDoc file of the book carries its copyright line;
  - every relative link in a Markdown file leads somewhere.
Finished tasks and board findings are records and are not checked for links.
"""
import re, subprocess, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HOME = re.compile(r"(?:[A-Za-z]:[\\/]+Users|/home|/Users)[\\/]+(?![<%$.{*])[A-Za-z0-9_-]+")
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}")
ALLOWED = re.compile(r"noreply@anthropic\.com|.+@example\.(?:com|org|net)")   # neither is a person's
LINK = re.compile(r"\]\(([^)\s]+)\)")


def main():
    listed = subprocess.run(["git", "ls-files", "-z", "-co", "--exclude-standard"], cwd=ROOT,
                            capture_output=True, check=True).stdout.decode("utf-8")
    faults = []
    for name in filter(None, listed.split("\0")):
        path = ROOT / name
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        for number, line in enumerate(text.splitlines(), 1):
            if HOME.search(line):
                faults.append(f"{name}:{number}: a home folder path")
            if any(not ALLOWED.fullmatch(found) for found in EMAIL.findall(line)):
                faults.append(f"{name}:{number}: an email address")
        if name.startswith("Book/") and name.endswith(".adoc") and "Copyright (c)" not in text:
            faults.append(f"{name}: no copyright line")
        if name.endswith(".md") and not name.startswith("Tasks/Done/"):
            for target in LINK.findall(text):
                file = target.split("#")[0]
                if file and not re.match(r"[a-z]+:", file) and not (path.parent / file).exists():
                    faults.append(f"{name}: broken link {target}")
    for fault in faults:
        print(fault)
    print(f"Audit: {len(faults)} fault(s).")
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main())
