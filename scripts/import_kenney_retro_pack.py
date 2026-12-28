#!/usr/bin/env python3
"""Safely import Kenney's CC0 Animated Characters Retro pack into Code Realm."""
from __future__ import annotations
import argparse, hashlib, json, shutil, zipfile
from datetime import datetime, timezone
from pathlib import Path, PurePosixPath

PACK_ID = "kenney.animated-characters-retro"
SOURCE_PAGE = "https://kenney.nl/assets/animated-characters-retro"
MIRROR_PAGE = "https://opengameart.org/content/animated-characters-3"
DOWNLOAD_URL = "https://opengameart.org/sites/default/files/kenney_animated-characters-retro.zip"
ALLOWED = {".glb", ".gltf", ".bin", ".fbx", ".obj", ".png", ".jpg", ".jpeg",
           ".webp", ".tga", ".dds", ".mtl", ".txt", ".md", ".pdf", ".svg"}
MAX_ARCHIVE = 25 * 1024 * 1024
MAX_UNPACKED = 200 * 1024 * 1024
MAX_FILES = 500

def digest(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--archive", required=True, type=Path)
    ap.add_argument("--project-root", required=True, type=Path)
    args = ap.parse_args()
    archive, root = args.archive.resolve(), args.project_root.resolve()
    if not archive.is_file() or archive.stat().st_size <= 0 or archive.stat().st_size > MAX_ARCHIVE:
        raise SystemExit("ASSET_IMPORT_FAIL | missing, empty, or oversized archive")
    if not zipfile.is_zipfile(archive):
        raise SystemExit("ASSET_IMPORT_FAIL | download is not a ZIP archive")
    raw = archive.read_bytes()
    archive_hash = digest(raw)
    asset_root = root / "assets/models/third_party/kenney/animated_characters_retro"
    original_root = root / "GAME_DELIVERY/Original_Assets"
    manifest_path = root / "assets/models/third_party/kenney/manifests/animated_characters_retro.json"
    asset_root.mkdir(parents=True, exist_ok=True)
    original_root.mkdir(parents=True, exist_ok=True)
    copied = []
    total = runtime = source_models = 0

    with zipfile.ZipFile(archive) as zf:
        infos = [i for i in zf.infolist() if not i.is_dir()]
        if not infos or len(infos) > MAX_FILES:
            raise SystemExit(f"ASSET_IMPORT_FAIL | unexpected file count: {len(infos)}")
        for info in infos:
            name = info.filename
            if not name or "\\" in name:
                raise SystemExit(f"ASSET_IMPORT_FAIL | unsafe path: {name!r}")
            member = PurePosixPath(name)
            if member.is_absolute() or any(p in {"", ".", ".."} for p in member.parts):
                raise SystemExit(f"ASSET_IMPORT_FAIL | unsafe path: {name!r}")
            if any(p.startswith("__MACOSX") for p in member.parts):
                continue
            total += info.file_size
            if info.file_size < 0 or total > MAX_UNPACKED:
                raise SystemExit("ASSET_IMPORT_FAIL | expanded archive exceeds safety limit")
            suffix, basename = Path(member.name).suffix.lower(), member.name.lower()
            if suffix not in ALLOWED and basename not in {"license", "readme", "credits"}:
                # Never extract or execute scripts, executables, installers, or unknown formats.
                continue
            payload = zf.read(info)
            if len(payload) != info.file_size:
                raise SystemExit(f"ASSET_IMPORT_FAIL | truncated member: {name}")
            destination = asset_root.joinpath(*member.parts)
            destination.parent.mkdir(parents=True, exist_ok=True)
            item_hash = digest(payload)
            if destination.exists():
                if digest(destination.read_bytes()) != item_hash:
                    raise SystemExit(f"ASSET_IMPORT_FAIL | refusing to overwrite changed file: {name}")
            else:
                destination.write_bytes(payload)
            copied.append({
                "path": destination.relative_to(root).as_posix(),
                "source_path_in_archive": member.as_posix(),
                "size_bytes": len(payload), "sha256": item_hash,
                "extension": suffix or "(text)"
            })
            if suffix in {".glb", ".gltf", ".fbx", ".obj"}:
                source_models += 1
            if suffix in {".glb", ".gltf"}:
                runtime += 1

    if runtime == 0 or source_models == 0:
        raise SystemExit("ASSET_IMPORT_FAIL | no GLB/glTF runtime models found")
    original_zip = original_root / "kenney_animated_characters_retro.zip"
    if original_zip.exists() and digest(original_zip.read_bytes()) != archive_hash:
        raise SystemExit("ASSET_IMPORT_FAIL | refusing to replace a different original archive")
    if not original_zip.exists():
        shutil.copy2(archive, original_zip)

    manifest = {
      "asset_id": PACK_ID, "pack_name": "Animated Characters Retro", "creator": "Kenney",
      "version": "1.2 (creator page update 2026-12-16)",
      "acquired_at_utc": datetime.now(timezone.utc).isoformat(),
      "license": {
        "spdx": "CC0-1.0", "status": "verified", "commercial_use": True,
        "modification": True, "redistribution": True, "attribution_required": False,
        "attribution_requested": "Kenney.nl (optional)",
        "evidence": [SOURCE_PAGE, MIRROR_PAGE, "https://creativecommons.org/publicdomain/zero/1.0/"],
        "review_note": "Creator page identifies CC0; OpenGameArt creator listing identifies Kenney as author and CC0."
      },
      "source": {
        "download_url": DOWNLOAD_URL, "creator_page": SOURCE_PAGE, "mirror_listing": MIRROR_PAGE,
        "archive_file": original_zip.relative_to(root).as_posix(),
        "archive_size_bytes": len(raw), "archive_sha256": archive_hash
      },
      "expected_source_listing": {"character_skins": 5, "body_types": 4, "animations": 10, "formats": ["FBX", "GLB"]},
      "import_policy": {
        "runtime_format_preference": ["GLB", "glTF"], "untrusted_code_executed": False,
        "Godot_import_and_rig_validation_required": True, "visual_review_required": True
      },
      "file_count": len(copied), "runtime_model_count": runtime,
      "source_model_count": source_models, "files": sorted(copied, key=lambda x: x["path"])
    }
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"KENNEY_PACK_IMPORTED | files={len(copied)} | runtime_models={runtime} | source_models={source_models} | archive_sha256={archive_hash}")
    print(f"KENNEY_MANIFEST | {manifest_path.relative_to(root).as_posix()}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
