#!/usr/bin/env python3
"""Validate that every extension registry entry points to a matching Lua file."""

import json
import re
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / "index.json"


def main() -> None:
    entries = json.loads(INDEX.read_text(encoding="utf-8"))
    if not isinstance(entries, list):
        raise SystemExit("index.json must contain an array")

    seen = set()
    for entry in entries:
        if not isinstance(entry, dict):
            raise SystemExit("every index entry must be an object")

        extension_id = entry.get("id")
        url = entry.get("url")
        if not isinstance(extension_id, str) or not re.fullmatch(r"[A-Za-z0-9_.-]+", extension_id):
            raise SystemExit(f"invalid extension id: {extension_id!r}")
        if extension_id in seen:
            raise SystemExit(f"duplicate extension id: {extension_id}")
        seen.add(extension_id)

        parsed = urlparse(url or "")
        prefix = "/cab1cab1/bookfetch-extensions/main/extensions/"
        if parsed.scheme != "https" or parsed.netloc != "raw.githubusercontent.com":
            raise SystemExit(f"{extension_id}: URL must use raw.githubusercontent.com over HTTPS")
        if not parsed.path.startswith(prefix):
            raise SystemExit(f"{extension_id}: URL does not point into this repository")
        relative = parsed.path[len(prefix):]
        if "/" in relative or not relative.endswith(".lua"):
            raise SystemExit(f"{extension_id}: invalid extension file path")

        source = ROOT / "extensions" / relative
        if not source.is_file():
            raise SystemExit(f"{extension_id}: missing source file {source.relative_to(ROOT)}")

        lua = source.read_text(encoding="utf-8")
        declared = re.search(r'\bid\s*=\s*"([^"]+)"', lua)
        if not declared or declared.group(1) != extension_id:
            raise SystemExit(f"{extension_id}: Lua file declares a different or missing id")

        for function_name in ("search", "chapters", "pages"):
            if not re.search(rf'\b{function_name}\s*=\s*function\s*\(', lua):
                raise SystemExit(f"{extension_id}: missing {function_name} function")

    print(f"Validated {len(entries)} extension registry entries.")


if __name__ == "__main__":
    main()
