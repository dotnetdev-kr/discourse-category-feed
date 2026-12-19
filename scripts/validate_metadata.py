#!/usr/bin/env python3
"""Check release identifiers and theme metadata before publishing."""
import json
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[1]
metadata = json.loads((root / "about.json").read_text(encoding="utf-8"))
assert metadata.get("component") is True, "This must be a theme component"
assert metadata.get("modifiers", {}).get("serialize_topic_excerpts") is True
version = metadata["theme_version"]
assert re.fullmatch(r"[0-9]+\.[0-9]+\.[0-9]+", version), version
assert (root / "LICENSE").exists(), "Apache-2.0 license file is required"
if len(sys.argv) == 2:
    assert sys.argv[1] == f"v{version}", "Tag must match about.json theme_version"
print("Theme metadata valid:", version)
