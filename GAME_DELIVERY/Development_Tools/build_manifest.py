"""Write a CSV inventory of every delivery file except the manifest itself."""
from __future__ import annotations

import csv
import hashlib
from pathlib import Path

root = Path(__file__).resolve().parents[1]
manifest = root / "Build_Reports" / "delivery_manifest.csv"
manifest.parent.mkdir(parents=True, exist_ok=True)
rows = []
for path in sorted(
    p for p in root.rglob("*")
    if p.is_file()
    and p != manifest
    and ".godot" not in p.relative_to(root).parts
    and "__pycache__" not in p.relative_to(root).parts
):
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    rows.append((path.relative_to(root).as_posix(), path.stat().st_size, digest.hexdigest()))

with manifest.open("w", newline="", encoding="utf-8") as destination:
    writer = csv.writer(destination)
    writer.writerow(("path", "bytes", "sha256"))
    writer.writerows(rows)

print(f"Wrote {manifest} with {len(rows)} files; manifest excludes its own hash row.")
