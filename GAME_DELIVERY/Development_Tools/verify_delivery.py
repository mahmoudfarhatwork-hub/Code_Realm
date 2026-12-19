"""Verify that the manifest matches the Git index and checked-out delivery files."""
from __future__ import annotations

import csv
import hashlib
import subprocess
from pathlib import Path, PurePosixPath

delivery_root = Path(__file__).resolve().parents[1]
repo_root = delivery_root.parent
manifest = delivery_root / "Build_Reports" / "delivery_manifest.csv"
manifest_relative = "GAME_DELIVERY/Build_Reports/delivery_manifest.csv"
if not manifest.is_file():
    raise SystemExit(f"Missing manifest: {manifest}")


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
            raise SystemExit("Git index contains an unresolved merge entry; resolve it before verifying.")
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
            raise SystemExit("Truncated Git blob while verifying delivery.")
        blobs[object_id] = raw[data_start:data_end]
        cursor = data_end + 1
    return blobs


def is_delivery_file(relative: str) -> bool:
    if relative.startswith("GAME_DELIVERY/"):
        if relative == manifest_relative:
            return False
    elif not relative.startswith("addons/limboai/"):
        return False
    parts = relative.split("/")
    if ".godot" in parts or "__pycache__" in parts:
        return False
    return not relative.lower().endswith(".log")


def manifest_path(relative: str) -> str:
    return relative.removeprefix("GAME_DELIVERY/") if relative.startswith("GAME_DELIVERY/") else relative


def git_path_for_manifest(relative: str) -> str:
    return relative if relative.startswith("addons/limboai/") else "GAME_DELIVERY/" + relative


entries = git_index_entries()
if manifest_relative not in entries:
    raise SystemExit("The manifest itself is not staged/tracked in Git. Run git add on it before verification.")

selected_entries = {path: data for path, data in entries.items() if is_delivery_file(path)}
object_ids = {object_id for _, object_id in selected_entries.values()}
object_ids.add(entries[manifest_relative][1])
blobs = load_blobs(object_ids)
errors: list[str] = []

if manifest.read_bytes() != blobs[entries[manifest_relative][1]]:
    errors.append("Manifest has unstaged changes; run git add GAME_DELIVERY/Build_Reports/delivery_manifest.csv.")

tracked_delivery = {manifest_path(path) for path in selected_entries}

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

        path_parts = PurePosixPath(relative).parts
        if not relative or PurePosixPath(relative).is_absolute() or ".." in path_parts:
            errors.append(f"Invalid manifest path: {relative}")
            continue

        git_path = git_path_for_manifest(relative)
        if git_path not in selected_entries:
            errors.append(f"Manifest file is not a staged delivery file: {relative}")
            continue

        data = blobs[selected_entries[git_path][1]]
        try:
            expected_size = int(row["bytes"])
        except (TypeError, ValueError):
            errors.append(f"Invalid byte count: {relative}")
            continue
        if len(data) != expected_size:
            errors.append(f"Git-index size mismatch: {relative}")
            continue

        expected_hash = row["sha256"].strip().lower()
        actual_hash = hashlib.sha256(data).hexdigest()
        if len(expected_hash) != 64 or actual_hash != expected_hash:
            errors.append(f"Git-index SHA-256 mismatch: {relative}")

        file_path = repo_root / Path(git_path)
        if not file_path.is_file():
            errors.append(f"Missing working-tree file: {relative}")
            continue
        if file_path.read_bytes() != data:
            errors.append(f"Working-tree file differs from staged Git content: {relative}")

for missing in sorted(tracked_delivery - listed):
    errors.append(f"Staged delivery file omitted from manifest: {missing}")

# A Windows V1 package with the GDExtension descriptor but without both native
# libraries is not runnable. Require the verified binaries in the staged index.
required_runtime_paths = (
    "addons/limboai/bin/liblimboai.windows.editor.x86_64.dll",
    "addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll",
)
for runtime_path in required_runtime_paths:
    if runtime_path not in selected_entries:
        errors.append(f"Required Windows V1 runtime library is not staged in Git: {runtime_path}")
        continue
    runtime_data = blobs[selected_entries[runtime_path][1]]
    if not runtime_data:
        errors.append(f"Required Windows V1 runtime library is empty: {runtime_path}")
    manifest_path = runtime_path.removeprefix("GAME_DELIVERY/")
    if manifest_path not in listed:
        errors.append(f"Required Windows V1 runtime library is absent from the manifest: {manifest_path}")

extension_path = "addons/limboai/bin/limboai.gdextension"
extension_entry = selected_entries.get(extension_path)
if extension_entry is None:
    errors.append("LimboAI .gdextension descriptor is not staged in Git.")
else:
    extension_text = blobs[extension_entry[1]].decode("utf-8", errors="replace")
    expected_libraries = (
        'windows.debug.x86_64 = "res://addons/limboai/bin/liblimboai.windows.editor.x86_64.dll"',
        'windows.release.x86_64 = "res://addons/limboai/bin/liblimboai.windows.template_release.x86_64.dll"',
    )
    for library_line in expected_libraries:
        if library_line not in extension_text:
            errors.append(f"LimboAI descriptor is missing required Windows mapping: {library_line}")

version_path = "addons/limboai/version.txt"
version_entry = selected_entries.get(version_path)
if version_entry is None:
    errors.append("LimboAI version.txt is not staged in Git.")
elif blobs[version_entry[1]].decode("utf-8", errors="replace").strip() != "v1.9.0":
    errors.append("Staged LimboAI addon version is not the pinned v1.9.0 release.")

if errors:
    print("DELIVERY_VERIFY=FAIL")
    for error in errors:
        print("FAIL | " + error)
    raise SystemExit(1)

print(f"DELIVERY_VERIFY=PASS | files={len(listed)} | source=git-index")
