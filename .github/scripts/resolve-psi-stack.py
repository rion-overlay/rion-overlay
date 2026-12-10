#!/usr/bin/env python3
"""Validate the package graph without installing packages.

A clean stage3 is not a desktop. Allow Portage to propose USE changes for
Gentoo dependencies only; never relax overlay USE flags, keywords or masks.
"""
import re
import subprocess
import sys
from pathlib import Path

from portage.dep import Atom

OVERLAY = Path("/var/db/repos/rion")
GENTOO = Path("/var/db/repos/gentoo")
USE_FILE = Path("/etc/portage/package.use/zz-audit-dependencies")
MAX_ATTEMPTS = 12


def proposed_use_changes(output):
    in_use_section = False
    changes = []
    for line in output.splitlines():
        if line.startswith("The following "):
            in_use_section = line.startswith("The following USE changes ")
            continue
        if not in_use_section or not line.startswith(("=", ">=")):
            continue
        fields = line.split()
        if len(fields) < 2 or not all(
            re.fullmatch(r"-?[A-Za-z0-9][A-Za-z0-9_+@.-]*", flag)
            for flag in fields[1:]
        ):
            continue
        atom = Atom(fields[0], allow_repo=True)
        if atom.repo not in (None, "gentoo") or (OVERLAY / atom.cp).is_dir():
            raise RuntimeError(f"Refusing to change overlay USE flags: {line}")
        if not (GENTOO / atom.cp).is_dir():
            raise RuntimeError(f"Unknown Gentoo dependency: {line}")
        if atom.repo is None:
            fields[0] += "::gentoo"
        changes.append(" ".join(fields))
    return changes


def main():
    command = [
        "emerge", "--pretend", "--verbose", "--oneshot", "--emptytree",
        "--with-bdeps=y", "--backtrack=100", "--color=n",
        "--autounmask=y", "--autounmask-use=y", "--autounmask-backtrack=y",
        "--autounmask-keep-masks=y", "--autounmask-keep-keywords=y",
        "--autounmask-license=n", "--autounmask-write=n", *sys.argv[1:],
    ]
    if not sys.argv[1:]:
        raise RuntimeError("No package targets")
    for attempt in range(1, MAX_ATTEMPTS + 1):
        print(f"Dependency validation attempt {attempt}/{MAX_ATTEMPTS}", flush=True)
        result = subprocess.run(
            command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, check=False,
        )
        print(result.stdout, flush=True)
        if result.returncode == 0:
            return 0
        changes = proposed_use_changes(result.stdout)
        if not changes:
            raise RuntimeError("Dependency resolution failed without acceptable USE adjustments")
        old = USE_FILE.read_text().splitlines() if USE_FILE.exists() else []
        new = [line for line in dict.fromkeys(changes) if line not in old]
        if not new:
            raise RuntimeError("Dependency resolution made no progress")
        print("Applying Gentoo-only USE adjustments:\n" + "\n".join(new), flush=True)
        with USE_FILE.open("a") as stream:
            stream.write("\n".join(new) + "\n")
    raise RuntimeError("Dependency resolution exceeded the bounded retry limit")


if __name__ == "__main__":
    sys.exit(main())
