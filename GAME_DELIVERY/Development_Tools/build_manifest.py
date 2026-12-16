"""Build a SHA-256 manifest from files staged/tracked by Git."""
from __future__ import annotations
import csv
import hashlib
import subprocess
from pathlib import Path

delivery_root = Path(__file__).resolve().parents[1]
repo_root = delivery_root.parent
manifest = delivery_root / "Build_Reports" / "delivery_manifest.csv"
manifest.parent.mkdir(parents=True, exist_ok=True)

result = subprocess.run(
    ["git", "-C", str(repo_root), "ls-files", "--cached", "-z"],
    check=True, capture_output=True,
)
paths = []
for raw in result.stdout.split(b"\0"):
    if not raw:
        continue
    relative = raw.decode("utf-8", errors="strict").replace("\\", "/")
    if not relative.startswith("GAME_DELIVERY/"):
        continue
    absolute = repo_root / Path(relative)
    if not absolute.is_file() or absolute.resolve() == manifest.resolve():
        continue
    if ".godot" in absolute.parts or "__pycache__" in absolute.parts or absolute.suffix.lower() == ".log":
        continue
    paths.append(absolute)

rows = []
for path in sorted(set(paths)):
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for block in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(block)
    rows.append((path.relative_to(delivery_root).as_posix(), path.stat().st_size, digest.hexdigest()))

with manifest.open("w", newline="", encoding="utf-8") as destination:
    writer = csv.writer(destination)
    writer.writerow(("path", "bytes", "sha256"))
    writer.writerows(rows)

print(f"Wrote {manifest} with {len(rows)} staged/tracked delivery files.")
print("Stage intended source archives before generating the manifest. The manifest excludes itself, ignored logs, and Godot caches.")
