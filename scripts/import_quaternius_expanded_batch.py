"""Verify and copy the pinned expanded Quaternius CC0 batch into Code Realm.

The source archive is treated as untrusted data. No model or script content from
the archive is executed; each GLB and manifest is checked before it is copied.
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import sys
import zipfile

SOURCE_REPO = "mahmoudfarhatwork-hub/Code_Realm_Assets"
SOURCE_COMMIT = "2a89fff174814185ecbc87556f8d882de6760849bbaef854e7e766bd13a2b28e"
SOURCE_REPORT = "reports/imports/quaternius-safe-static-expanded.json"
SOURCE_MODEL_PREFIX = "assets/candidates/quaternius/expanded/"
SOURCE_MANIFEST_PREFIX = "manifests/imported/quaternius/expanded/"
TARGET_PREFIX = "assets/models/third_party/quaternius/expanded/"
TARGET_MANIFEST_PREFIX = "assets/models/third_party/quaternius/manifests/expanded/"
TARGET_REPORT = "assets/models/third_party/quaternius/EXPANDED_ASSET_IMPORT_REPORT.json"
EXPECTED_BATCH_ID = "quaternius-safe-static-expanded-2026-12-28"
EXPECTED_DATASET_SHA = "4f4ad38960aafc5918fd039e32b081953d956dcd"
EXPECTED_ASSET_COUNT = 209


def safe_relative(value: str, prefix: str) -> str:
    path = PurePosixPath(value)
    if (
        path.is_absolute()
        or ".." in path.parts
        or "\\" in value
        or not value.startswith(prefix)
    ):
        raise ValueError(f"Unsafe or unexpected repository path: {value!r}")
    return value


def unique_match(names: list[str], suffix: str) -> str:
    matches = [name for name in names if name.endswith("/" + suffix)]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {suffix}; found {len(matches)}")
    return matches[0]


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--archive", required=True, type=Path)
    parser.add_argument("--project-root", required=True, type=Path)
    args = parser.parse_args()

    archive_path = args.archive.resolve(strict=True)
    project_root = args.project_root.resolve(strict=True)
    with zipfile.ZipFile(archive_path) as archive:
        names = archive.namelist()
        report_entry = unique_match(names, SOURCE_REPORT)
        source_report = json.loads(archive.read(report_entry))

        revision = source_report.get("dataset_revision", {})
        if (
            source_report.get("batch_id") != EXPECTED_BATCH_ID
            or source_report.get("license") != "CC0-1.0"
            or source_report.get("asset_count_new") != EXPECTED_ASSET_COUNT
            or revision.get("sha") != EXPECTED_DATASET_SHA
        ):
            raise ValueError("Source expanded asset report does not match the pinned batch")

        items = source_report.get("assets")
        if not isinstance(items, list) or len(items) != EXPECTED_ASSET_COUNT:
            raise ValueError(f"Expected {EXPECTED_ASSET_COUNT} source models")
        asset_ids = [item.get("asset_id") for item in items]
        if any(not isinstance(value, str) for value in asset_ids) or len(set(asset_ids)) != len(asset_ids):
            raise ValueError("Source report contains invalid or duplicate asset IDs")

        imported = []
        total_bytes = 0
        for item in items:
            asset_id = item["asset_id"]
            source_relative = safe_relative(str(item.get("path", "")), SOURCE_MODEL_PREFIX)
            source_parts = PurePosixPath(source_relative).parts
            relative_pack_path = PurePosixPath(*source_parts[len(PurePosixPath(SOURCE_MODEL_PREFIX).parts):])
            if not relative_pack_path.parts or relative_pack_path.suffix.lower() != ".glb":
                raise ValueError(f"Invalid GLB source path for {asset_id}")

            source_entry = unique_match(names, source_relative)
            data = archive.read(source_entry)
            actual_sha = hashlib.sha256(data).hexdigest()
            if (
                len(data) != int(item.get("size_bytes", -1))
                or actual_sha != item.get("sha256")
                or data[:4] != b"glTF"
            ):
                raise ValueError(f"GLB size/hash/header verification failed for {asset_id}")

            source_manifest_relative = safe_relative(
                str(item.get("manifest_path", "")), SOURCE_MANIFEST_PREFIX
            )
            source_manifest_entry = unique_match(names, source_manifest_relative)
            manifest = json.loads(archive.read(source_manifest_entry))
            license_record = manifest.get("license", {})
            if (
                license_record.get("name") != "CC0-1.0"
                or license_record.get("status") != "verified"
                or license_record.get("author") != "Quaternius"
                or license_record.get("commercial_use") is not True
                or license_record.get("redistribution") is not True
                or license_record.get("modifications") is not True
                or manifest.get("content_sha256") != actual_sha
                or manifest.get("metadata", {}).get("catalog_dataset_revision") != EXPECTED_DATASET_SHA
            ):
                raise ValueError(f"CC0 license/provenance verification failed for {asset_id}")

            pack_slug = str(item.get("pack_slug", ""))
            if not pack_slug or "/" in pack_slug or "\\" in pack_slug or pack_slug in {".", ".."}:
                raise ValueError(f"Invalid pack slug for {asset_id}")

            target_relative = TARGET_PREFIX + pack_slug + "/" + relative_pack_path.name
            target_path = project_root / target_relative
            target_path.parent.mkdir(parents=True, exist_ok=True)
            if target_path.exists() and hashlib.sha256(target_path.read_bytes()).hexdigest() != actual_sha:
                raise FileExistsError(f"Refusing to overwrite a different existing model: {target_path}")
            if not target_path.exists():
                target_path.write_bytes(data)

            manifest["primary_file"] = target_relative
            manifest.setdefault("metadata", {}).update({
                "imported_into_repository": "mahmoudfarhatwork-hub/Code_Realm",
                "source_assets_repository": SOURCE_REPO,
                "source_assets_commit": SOURCE_COMMIT,
                "review_status": "pending_human_visual_and_gameplay_review",
                "release_status": "blocked_until_human_approval",
            })
            target_manifest_relative = TARGET_MANIFEST_PREFIX + asset_id + ".json"
            target_manifest_path = project_root / target_manifest_relative
            target_manifest_path.parent.mkdir(parents=True, exist_ok=True)
            serialized_manifest = json.dumps(
                manifest, ensure_ascii=False, indent=2, sort_keys=True
            ) + "\n"
            if (
                target_manifest_path.exists()
                and target_manifest_path.read_text(encoding="utf-8") != serialized_manifest
            ):
                raise FileExistsError(f"Refusing to overwrite a different manifest: {target_manifest_path}")
            target_manifest_path.write_text(serialized_manifest, encoding="utf-8")

            imported.append({
                "asset_id": asset_id,
                "name": item.get("title", asset_id),
                "kind": item.get("kind"),
                "pack": item.get("pack", ""),
                "pack_slug": pack_slug,
                "path": target_relative,
                "source_catalog_id": item.get("catalog_id"),
                "source_url": item.get("source_url"),
                "license": "CC0-1.0",
                "size_bytes": len(data),
                "sha256": actual_sha,
                "triangle_count": item.get("triangle_count", 0),
                "mesh_count": item.get("mesh_count", 0),
                "primitive_count": item.get("primitive_count", 0),
                "manifest_path": target_manifest_relative,
            })
            total_bytes += len(data)
            print(f"GAME_ASSET_COPIED | {asset_id} | bytes={len(data)} | sha256={actual_sha}")

        final_report = {
            "batch_id": EXPECTED_BATCH_ID,
            "source_assets_repository": SOURCE_REPO,
            "source_assets_commit": SOURCE_COMMIT,
            "dataset_revision": EXPECTED_DATASET_SHA,
            "license": "CC0-1.0",
            "godot_target": "4.8",
            "asset_count": len(imported),
            "total_bytes": total_bytes,
            "status": "copied_pending_godot_and_visual_review",
            "assets": sorted(imported, key=lambda value: value["asset_id"]),
        }
        report_path = project_root / TARGET_REPORT
        report_path.parent.mkdir(parents=True, exist_ok=True)
        report_path.write_text(
            json.dumps(final_report, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
        print(f"GAME_EXPANDED_ASSET_IMPORT_COMPLETE | assets={len(imported)} | bytes={total_bytes}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"GAME_EXPANDED_ASSET_IMPORT_FAILED: {exc}", file=sys.stderr)
        raise
