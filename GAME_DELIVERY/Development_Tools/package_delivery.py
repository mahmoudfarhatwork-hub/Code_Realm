"""Create a reproducible ZIP, excluding generated Godot and Python caches."""
from __future__ import annotations

import argparse
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--output", type=Path, default=root.parent / "outputs" / "GAME_DELIVERY.zip")
args = parser.parse_args()
output = args.output.resolve()
output.parent.mkdir(parents=True, exist_ok=True)
with ZipFile(output, "w", compression=ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
    for path in sorted(p for p in root.rglob("*") if p.is_file()):
        relative = path.relative_to(root)
        if ".godot" in relative.parts or "__pycache__" in relative.parts:
            continue
        archive.write(path, Path("GAME_DELIVERY") / relative)
print(f"Created {output} ({output.stat().st_size:,} bytes)")
