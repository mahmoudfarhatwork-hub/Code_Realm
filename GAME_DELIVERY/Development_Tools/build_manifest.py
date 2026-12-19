"""Build SHA-256 delivery manifest from the exact Git index snapshot."""
from __future__ import annotations

import csv
import hashlib
import subprocess
from pathlib import Path

delivery_root = Path(__file__).resolve().parents[1]
repo_root = delivery_root.parent
manifest = delivery_root / "Build_Reports" / "delivery_manifest.csv"
manifest.parent.mkdir(parents=True, exist_ok=True)


def git_index_entries() -> dict[str, tuple[str, str]]:
    result = subprocess.run(
        ["git", "-C", str(repo_root), "ls-files", "--stage", "-z"],
        check=True,
        capture_output=True,
    )
    entries: dict[str, tuple[str, str]] = {}
    for record in result.stdout.split(b"\0"):
        if not record:
            continue
        metadata, raw_path = record.split(b"\t", 1)
        mode, object_id, stage = metadata.decode("ascii").split()
        if stage != "0":
            raise SystemExit("Git index contains an unresolved merge entry; resolve it before building.")
        relative = raw_path.decode("utf-8", errors="strict").replace("\\", "/")
        entries[relative] = (mode, object_id)
    return entries


def load_blobs(object_ids: set[str]) -> dict[str, bytes]:
    if not object_ids:
        return {}
    payload = ("\n".join(sorted(object_ids)) + "\n").encode("ascii")
    result = subprocess.run(
        ["git", "-C", str(repo_root), "cat-file", "--batch"],
        input=payload,
        check=True,
        capture_output=True,
    )
    blobs: dict[str, bytes] = {}
    cursor = 0
    raw = result.stdout
    while cursor < len(raw):
        header_end = raw.find(b"\n", cursor)
        if header_end < 0:
            raise SystemExit("Invalid response from git cat-file --batch.")
        header = raw[cursor:header_end].decode("ascii").split()
        if len(header) != 3 or header[1] != "blob":
            raise SystemExit("A staged delivery entry is not a regular Git blob.")
        object_id = header[0]
        size = int(header[2])
        data_start = header_end + 1
        data_end = data_start + size
        if data_end >= len(raw) or raw[data_end:data_end + 1] != b"\n":
            raise SystemExit("Truncated Git blob while building delivery manifest.")
        blobs[object_id] = raw[data_start:data_end]
        cursor = data_end + 1
    return blobs


def manifest_path(relative: str) -> str:
    return relative.removeprefix("GAME_DELIVERY/") if relative.startswith("GAME_DELIVERY/") else relative


def is_delivery_file(relative: str) -> bool:
    if relative.startswith("GAME_DELIVERY/"):
        if relative == "GAME_DELIVERY/Build_Reports/delivery_manifest.csv":
            return False
    elif not relative.startswith("addons/limboai/"):
        return False
    parts = relative.split("/")
    if ".godot" in parts or "__pycache__" in parts:
        return False
    return not relative.lower().endswith(".log")


entries = git_index_entries()
selected = {
    path: object_id
    for path, (_, object_id) in entries.items()
    if is_delivery_file(path)
}
blobs = load_blobs(set(selected.values()))

rows = []
for relative in sorted(selected):
    data = blobs[selected[relative]]
    rows.append((
        manifest_path(relative),
        len(data),
        hashlib.sha256(data).hexdigest(),
    ))

with manifest.open("w", newline="", encoding="utf-8") as destination:
    writer = csv.writer(destination, lineterminator="\n")
    writer.writerow(("path", "bytes", "sha256"))
    writer.writerows(rows)

print(f"Wrote {manifest} with {len(rows)} Git-index delivery files.")
print("The manifest hashes staged Git blobs, not potentially modified working-tree files.")
print("Stage intended source assets before generation, then git add the generated manifest.")
