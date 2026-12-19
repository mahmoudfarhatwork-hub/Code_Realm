"""Create a deterministic ZIP from the exact, verified Git index snapshot."""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo

root = Path(__file__).resolve().parents[1]
repo_root = root.parent
parser = argparse.ArgumentParser()
parser.add_argument("--output", type=Path, default=repo_root / "outputs" / "GAME_DELIVERY.zip")
args = parser.parse_args()
output = args.output.resolve()
output.parent.mkdir(parents=True, exist_ok=True)

verify_script = root / "Development_Tools" / "verify_delivery.py"
verification = subprocess.run(
    [sys.executable, str(verify_script)],
    cwd=repo_root,
)
if verification.returncode != 0:
    raise SystemExit("Delivery verification failed; package generation was stopped.")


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
            raise SystemExit("Git index contains an unresolved merge entry; resolve it before packaging.")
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
            raise SystemExit("Truncated Git blob while packaging delivery.")
        blobs[object_id] = raw[data_start:data_end]
        cursor = data_end + 1
    return blobs


def is_delivery_file(relative: str) -> bool:
    parts = relative.split("/")
    excluded_roots = {"artifacts", "outputs", "build", "dist", ".godot", ".github"}
    if parts[0] in excluded_roots or ".godot" in parts or "__pycache__" in parts:
        return False
    return not relative.lower().endswith((".log", ".tmp", ".temp"))


entries = git_index_entries()
selected = {
    path: entry
    for path, entry in entries.items()
    if is_delivery_file(path)
}
object_ids = {object_id for _, object_id in selected.values()}
blobs = load_blobs(object_ids)

with ZipFile(output, "w", compression=ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
    for relative in sorted(selected):
        if output == (repo_root / Path(relative)).resolve():
            continue
        mode, object_id = selected[relative]
        info = ZipInfo(relative, date_time=(1980, 1, 1, 0, 0, 0))
        info.compress_type = ZIP_DEFLATED
        info.create_system = 3
        info.external_attr = int(mode, 8) << 16
        archive.writestr(info, blobs[object_id], compress_type=ZIP_DEFLATED, compresslevel=6)

print(f"Created {output} ({output.stat().st_size:,} bytes) from {len(selected)} verified Git-index files.")
print("The archive contains staged Git blob contents, not unstaged working-tree edits.")
