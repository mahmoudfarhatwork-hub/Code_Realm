"""Create a reproducible ZIP from staged Git delivery files."""
from __future__ import annotations
import argparse
import subprocess
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

root = Path(__file__).resolve().parents[1]
repo_root = root.parent
parser = argparse.ArgumentParser()
parser.add_argument("--output", type=Path, default=repo_root / "outputs" / "GAME_DELIVERY.zip")
args = parser.parse_args()
output = args.output.resolve()
output.parent.mkdir(parents=True, exist_ok=True)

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
    path = repo_root / Path(relative)
    if path.resolve() == output:
        continue
    if not path.is_file():
        raise SystemExit(f"Tracked delivery file is missing from workspace: {relative}")
    if ".godot" in path.parts or "__pycache__" in path.parts or path.suffix.lower() == ".log":
        continue
    paths.append(path)

with ZipFile(output, "w", compression=ZIP_DEFLATED, compresslevel=6, allowZip64=True) as archive:
    for path in sorted(set(paths)):
        archive.write(path, path.relative_to(repo_root))
print(f"Created {output} ({output.stat().st_size:,} bytes) from {len(set(paths))} staged files.")
