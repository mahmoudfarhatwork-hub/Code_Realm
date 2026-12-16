"""Verify delivery manifest paths, sizes, hashes, and Git-index coverage."""
from __future__ import annotations
import csv
import hashlib
import subprocess
from pathlib import Path

delivery_root = Path(__file__).resolve().parents[1]
repo_root = delivery_root.parent
manifest = delivery_root / "Build_Reports" / "delivery_manifest.csv"
if not manifest.is_file():
    raise SystemExit(f"Missing manifest: {manifest}")

result = subprocess.run(
    ["git", "-C", str(repo_root), "ls-files", "--cached", "-z"],
    check=True, capture_output=True,
)
tracked = {
    item.decode("utf-8", errors="strict").replace("\\", "/")
    for item in result.stdout.split(b"\0") if item
}
tracked_delivery = {
    item.removeprefix("GAME_DELIVERY/")
    for item in tracked
    if item.startswith("GAME_DELIVERY/")
    and item != "GAME_DELIVERY/Build_Reports/delivery_manifest.csv"
    and ".godot" not in item.split("/")
    and "__pycache__" not in item.split("/")
    and not item.lower().endswith(".log")
}

errors: list[str] = []
listed: set[str] = set()
with manifest.open(newline="", encoding="utf-8-sig") as source:
    reader = csv.DictReader(source)
    if not {"path", "bytes", "sha256"}.issubset(set(reader.fieldnames or [])):
        raise SystemExit("Manifest header must contain path,bytes,sha256.")
    for row in reader:
        relative = row["path"].replace("\\", "/")
        if relative in listed:
            errors.append(f"Duplicate manifest entry: {relative}")
            continue
        listed.add(relative)
        if "GAME_DELIVERY/" + relative not in tracked:
            errors.append(f"Manifest file is not tracked by Git: {relative}")
        file_path = delivery_root / Path(relative)
        if not file_path.is_file():
            errors.append(f"Missing file: {relative}")
            continue
        if file_path.stat().st_size != int(row["bytes"]):
            errors.append(f"Size mismatch: {relative}")
            continue
        digest = hashlib.sha256()
        with file_path.open("rb") as item:
            for block in iter(lambda: item.read(1024 * 1024), b""):
                digest.update(block)
        if digest.hexdigest().lower() != row["sha256"].lower():
            errors.append(f"SHA-256 mismatch: {relative}")

for missing in sorted(tracked_delivery - listed):
    errors.append(f"Tracked delivery file omitted from manifest: {missing}")

if errors:
    print("DELIVERY_VERIFY=FAIL")
    for error in errors:
        print("FAIL | " + error)
    raise SystemExit(1)
print(f"DELIVERY_VERIFY=PASS | files={len(listed)}")
