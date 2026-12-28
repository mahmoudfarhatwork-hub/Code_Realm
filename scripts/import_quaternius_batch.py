"""Copy a pinned Quaternius CC0 batch from a ZIP as untrusted data; never execute model contents."""
from __future__ import annotations
import argparse
import hashlib
import json
from pathlib import Path, PurePosixPath
import sys
import zipfile

MODEL_PREFIX = "assets/candidates/quaternius/"
MANIFEST_PREFIX = "manifests/imported/quaternius/"
DEST_PREFIX = "assets/models/third_party/quaternius/"
REPORT_SUFFIX = "reports/imports/quaternius-cc0-starter.json"
EXPECTED_IDS = {
    "quaternius.building1-small", "quaternius.building2-small",
    "quaternius.building3-small", "quaternius.house1", "quaternius.rock3",
    "quaternius.palm-tree-2", "quaternius.grass-2", "quaternius.flower-1",
    "quaternius.bush-berries-1", "quaternius.computer",
    "quaternius.bookcase-books", "quaternius.chair", "quaternius.table",
}
SOURCE_COMMIT = "b904c1d6dc0ddbd3f2e049d24030e6c176b0e1d224e691ef6a7ecf18c4c2284a"


def safe_relative(value: str, prefix: str) -> str:
    path = PurePosixPath(value)
    if path.is_absolute() or ".." in path.parts or "\\" in value or not value.startswith(prefix):
        raise ValueError(f"Unsafe source path: {value!r}")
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
    project = args.project_root.resolve(strict=True)
    destination = project / DEST_PREFIX
    destination.mkdir(parents=True, exist_ok=True)

    with zipfile.ZipFile(args.archive.resolve(strict=True)) as archive:
        names = archive.namelist()
        report_name = unique_match(names, REPORT_SUFFIX)
        report = json.loads(archive.read(report_name))
        assets = report.get("assets")
        if report.get("license") != "CC0-1.0" or report.get("asset_count") != 13:
            raise ValueError("Source report is not the pinned CC0-1.0 13-asset batch")
        if not isinstance(assets, list) or {a.get("asset_id") for a in assets} != EXPECTED_IDS:
            raise ValueError("Unexpected model ID set in pinned report")

        imported = []
        total_bytes = 0
        for item in assets:
            asset_id = item["asset_id"]
            source_relative = safe_relative(str(item.get("path", "")), MODEL_PREFIX)
            relative_to_category = PurePosixPath(*PurePosixPath(source_relative).parts[3:])
            if not relative_to_category.parts or relative_to_category.suffix.lower() != ".glb":
                raise ValueError(f"Invalid GLB path for {asset_id}")
            source_name = unique_match(names, source_relative)
            data = archive.read(source_name)
            sha256 = hashlib.sha256(data).hexdigest()
            if len(data) != int(item.get("size_bytes", -1)) or sha256 != item.get("sha256"):
                raise ValueError(f"Source size/SHA-256 mismatch for {asset_id}")
            if len(data) < 20 or data[:4] != b"glTF":
                raise ValueError(f"Invalid GLB header for {asset_id}")

            manifest_name = unique_match(names, MANIFEST_PREFIX + asset_id + ".json")
            manifest = json.loads(archive.read(manifest_name))
            lic = manifest.get("license", {})
            if (lic.get("name") != "CC0-1.0" or lic.get("status") != "verified"
                    or lic.get("commercial_use") is not True
                    or lic.get("redistribution") is not True
                    or lic.get("modifications") is not True
                    or manifest.get("content_sha256") != sha256):
                raise ValueError(f"CC0 license/manifest check failed for {asset_id}")

            target_relative = DEST_PREFIX + relative_to_category.as_posix()
            target = project / target_relative
            target.parent.mkdir(parents=True, exist_ok=True)
            if target.exists() and hashlib.sha256(target.read_bytes()).hexdigest() != sha256:
                raise FileExistsError(f"Refusing to overwrite a different asset: {target}")
            if not target.exists():
                target.write_bytes(data)

            manifest["primary_file"] = target_relative
            manifest.setdefault("metadata", {}).update({
                "imported_into_repository": "mahmoudfarhatwork-hub/Code_Realm",
                "source_assets_repository": "mahmoudfarhatwork-hub/Code_Realm_Assets",
                "source_assets_commit": SOURCE_COMMIT,
                "review_status": "pending_human_visual_and_gameplay_review",
                "release_status": "blocked_until_human_approval",
            })
            manifest_target = destination / "manifests" / (asset_id + ".json")
            manifest_target.parent.mkdir(parents=True, exist_ok=True)
            manifest_target.write_text(json.dumps(manifest, ensure_ascii=False, indent=2, sort_keys=True) + "\n", encoding="utf-8")

            imported.append({
                "asset_id": asset_id, "name": item.get("title", asset_id),
                "kind": item.get("kind"), "path": target_relative,
                "source_url": item.get("source_url"), "license": "CC0-1.0",
                "size_bytes": len(data), "sha256": sha256,
            })
            total_bytes += len(data)
            print(f"THIRD_PARTY_ASSET_COPIED | {asset_id} | bytes={len(data)} | sha256={sha256}")

        final_report = {
            "batch_id": report.get("batch_id"),
            "source_assets_repository": "mahmoudfarhatwork-hub/Code_Realm_Assets",
            "source_assets_commit": SOURCE_COMMIT,
            "license": "CC0-1.0", "asset_count": len(imported),
            "total_bytes": total_bytes, "status": "imported_pending_visual_and_gameplay_review",
            "godot_target": "4.8", "assets": sorted(imported, key=lambda x: x["asset_id"]),
        }
        (destination / "ASSET_IMPORT_REPORT.json").write_text(
            json.dumps(final_report, ensure_ascii=False, indent=2, sort_keys=True) + "\n",
            encoding="utf-8",
        )
        print(f"THIRD_PARTY_IMPORT_COMPLETE | assets={len(imported)} | bytes={total_bytes}")
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        print(f"THIRD_PARTY_IMPORT_FAILED: {exc}", file=sys.stderr)
        raise
