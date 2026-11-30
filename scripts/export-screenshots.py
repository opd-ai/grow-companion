#!/usr/bin/env python3
"""Copy the app screenshots out of an `xcresulttool export attachments` folder.

Usage: export-screenshots.py <attachments-dir> <output-dir>

`xcresulttool export attachments` writes the attachments plus a manifest.json
that maps each one to the name the test gave it. Only attachments whose name
starts with a two-digit number (the harness's `09-home` style names) are copied,
so the screenshots Xcode takes automatically on a failure are dropped.
"""

import json
import os
import re
import shutil
import sys

NAME = re.compile(r"^\d{2}-[a-z0-9-]+$")


def attachments(node):
    """Yield every manifest entry that names an exported file."""
    if isinstance(node, dict):
        if "exportedFileName" in node:
            yield node
        for value in node.values():
            yield from attachments(value)
    elif isinstance(node, list):
        for item in node:
            yield from attachments(item)


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2

    source, target = sys.argv[1], sys.argv[2]
    manifest_path = os.path.join(source, "manifest.json")
    if not os.path.exists(manifest_path):
        print(f"No manifest at {manifest_path}", file=sys.stderr)
        return 1

    with open(manifest_path, encoding="utf-8") as handle:
        manifest = json.load(handle)

    os.makedirs(target, exist_ok=True)

    copied = 0
    for entry in attachments(manifest):
        name = os.path.splitext(os.path.basename(entry.get("suggestedHumanReadableName") or ""))[0]
        if not NAME.match(name):
            continue
        exported = os.path.join(source, entry["exportedFileName"])
        if not os.path.exists(exported):
            continue
        shutil.copyfile(exported, os.path.join(target, name + ".png"))
        copied += 1

    print(f"Copied {copied} screenshots to {target}")
    return 0 if copied else 1


if __name__ == "__main__":
    raise SystemExit(main())
