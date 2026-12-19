from __future__ import annotations

import csv
import argparse
import hashlib
import json
import pathlib
import shutil
import struct
import zipfile

PACKAGES = {
    "player_character_v1_package.zip": "player",
    "mentors.zip": "mentors",
    "npcs_3d_v1.zip": "npcs",
    "worlds_3d_v1.zip": "worlds",
    "enemies_obstacles_3d_v1.zip": "enemies_obstacles",
}


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def inspect_glb(data: bytes) -> dict:
    if len(data) < 20 or data[:4] != b"glTF":
        return {"parse_error": "Not a GLB v2 file"}
    version, declared = struct.unpack_from("<II", data, 4)
    if version != 2 or declared != len(data):
        raise ValueError(f"Invalid GLB header version={version}, declared={declared}, actual={len(data)}")
    offset = 12
    document = None
    while offset + 8 <= len(data):
        size, kind = struct.unpack_from("<II", data, offset)
        offset += 8
        chunk = data[offset : offset + size]
        offset += size
        if len(chunk) != size:
            raise ValueError("Truncated GLB chunk")
        if kind == 0x4E4F534A:
            document = json.loads(chunk.rstrip(b"\0 "))
    if document is None:
        raise ValueError("Missing JSON chunk")
    accessors = document.get("accessors", [])
    minima, maxima = [], []
    for accessor in accessors:
        if accessor.get("type") == "VEC3" and accessor.get("min") is not None and accessor.get("max") is not None:
            minima.append(accessor["min"])
            maxima.append(accessor["max"])
    bounds = None
    if minima:
        lo = [min(v[i] for v in minima) for i in range(3)]
        hi = [max(v[i] for v in maxima) for i in range(3)]
        bounds = {"min": lo, "max": hi, "span": [round(hi[i] - lo[i], 4) for i in range(3)], "basis": "union of local POSITION accessor bounds; node transforms not applied"}
    triangle_count = 0
    meshes = document.get("meshes", [])
    for mesh in meshes:
        for primitive in mesh.get("primitives", []):
            if primitive.get("mode", 4) == 4:
                index = primitive.get("indices")
                count = accessors[index].get("count", 0) if index is not None else accessors[primitive.get("attributes", {}).get("POSITION", -1)].get("count", 0)
                triangle_count += count // 3
    skins = document.get("skins", [])
    return {
        "glb_version": version,
        "nodes": len(document.get("nodes", [])),
        "meshes": len(meshes),
        "materials": len(document.get("materials", [])),
        "material_names": [m.get("name", "") for m in document.get("materials", [])],
        "skins": len(skins),
        "skin_joints": sum(len(s.get("joints", [])) for s in skins),
        "animations": len(document.get("animations", [])),
        "animation_names": [a.get("name", "") for a in document.get("animations", [])],
        "morph_targets": sum(len(p.get("targets", [])) for m in meshes for p in m.get("primitives", [])),
        "triangles": triangle_count,
        "dimensions": bounds,
    }


def main() -> None:
    parser = argparse.ArgumentParser(description="Audit supplied asset ZIPs and copy them into a delivery folder.")
    parser.add_argument("--source", type=pathlib.Path, required=True, help="Folder containing the supplied ZIP archives and standalone player GLB")
    parser.add_argument("--delivery", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parents[1], help="GAME_DELIVERY folder (defaults to this tool's parent)")
    args = parser.parse_args()
    source = args.source.resolve()
    delivery = args.delivery.resolve()
    project = delivery / "Game_Project"
    original = delivery / "Original_Assets"
    reports = delivery / "Build_Reports"
    original.mkdir(parents=True, exist_ok=True)
    reports.mkdir(parents=True, exist_ok=True)
    rows = []
    archive_rows = []
    for archive_path in sorted(source.glob("*.zip")):
        if archive_path.name in PACKAGES:
            continue
        shutil.copy2(archive_path, original / archive_path.name)
        with zipfile.ZipFile(archive_path) as archive:
            bad_entry = archive.testzip()
            if bad_entry is not None:
                raise ValueError(f"Archive CRC check failed: {archive_path.name}: {bad_entry}")
            archive_rows.append({"archive": archive_path.name, "bytes": archive_path.stat().st_size, "sha256": sha(archive_path.read_bytes()), "entries": len(archive.infolist()), "crc_test": "PASS"})
    for archive_name, category in PACKAGES.items():
        archive_path = source / archive_name
        shutil.copy2(archive_path, original / archive_name)
        with zipfile.ZipFile(archive_path) as archive:
            bad_entry = archive.testzip()
            if bad_entry is not None:
                raise ValueError(f"Archive CRC check failed: {archive_name}: {bad_entry}")
            archive_rows.append({"archive": archive_name, "bytes": archive_path.stat().st_size, "sha256": sha(archive_path.read_bytes()), "entries": len(archive.infolist()), "crc_test": "PASS"})
            for info in archive.infolist():
                if info.is_dir():
                    continue
                data = archive.read(info)
                suffix = pathlib.PurePosixPath(info.filename).suffix.lower()
                if suffix in (".glb", ".gltf", ".fbx", ".obj"):
                    details = inspect_glb(data) if suffix == ".glb" else {"inspection": "format present; needs importer validation"}
                    is_preview = "preview" in pathlib.PurePosixPath(info.filename).stem or "overview" in pathlib.PurePosixPath(info.filename).stem
                    row = {"archive": archive_name, "path": info.filename, "category": category, "bytes": len(data), "sha256": sha(data), "format": suffix, "preview_duplicate": is_preview, **details}
                    rows.append(row)
                    if suffix == ".glb" and not is_preview:
                        dest = project / "assets" / "models" / category / pathlib.PurePosixPath(info.filename).name
                        dest.parent.mkdir(parents=True, exist_ok=True)
                        dest.write_bytes(data)
                elif pathlib.PurePosixPath(info.filename).name.lower().startswith("readme") or pathlib.PurePosixPath(info.filename).name.lower().startswith("license"):
                    destination = original / "package_docs" / category / pathlib.PurePosixPath(info.filename).name
                    destination.parent.mkdir(parents=True, exist_ok=True)
                    destination.write_bytes(data)
    standalone = source / "player_character_v1.glb"
    shutil.copy2(standalone, original / standalone.name)
    rows.append({"archive": "standalone", "path": standalone.name, "category": "player", "bytes": standalone.stat().st_size, "sha256": sha(standalone.read_bytes()), "format": ".glb", "duplicate_of": "player_character_v1_package.zip", **inspect_glb(standalone.read_bytes())})
    # Keep the separately supplied standalone copy available in-project too, under a distinct source file name.
    standalone_dest = project / "assets" / "models" / "player" / "player_character_v1_standalone.glb"
    shutil.copy2(standalone, standalone_dest)
    (reports / "asset_inventory.json").write_text(json.dumps({"archives": archive_rows, "models": rows}, ensure_ascii=False, indent=2), encoding="utf-8")
    keys = sorted({key for row in rows for key in row})
    with (reports / "asset_inventory.csv").open("w", newline="", encoding="utf-8-sig") as f:
        writer = csv.DictWriter(f, fieldnames=keys, extrasaction="ignore")
        writer.writeheader()
        writer.writerows(rows)
    print(f"archives={len(archive_rows)} models={len(rows)} project_models={sum(not r.get('preview_duplicate') and r['format']=='.glb' for r in rows)}")
    for row in archive_rows:
        print(f"{row['archive']}: {row['crc_test']}, {row['entries']} entries")
    for category in sorted({r['category'] for r in rows}):
        subset = [r for r in rows if r['category'] == category and not r.get('preview_duplicate')]
        print(f"{category}: {len(subset)} source model(s), skins={sum(r.get('skins',0) for r in subset)}, animations={sum(r.get('animations',0) for r in subset)}")


if __name__ == "__main__":
    main()
