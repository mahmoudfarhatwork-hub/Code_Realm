#!/usr/bin/env python3
"""Check that the rendered screenshots are readable, nonblank, and distinct."""
from __future__ import annotations
import argparse, hashlib, sys
from pathlib import Path
from PIL import Image, ImageStat

REQUIRED = ("01-main-menu.png", "02-game-hud.png", "03-python-lab.png")

def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--directory", required=True, type=Path)
    root = ap.parse_args().directory
    signatures = set()
    for name in REQUIRED:
        path = root / name
        if not path.is_file() or path.stat().st_size < 10_000:
            print(f"VISUAL_QA_FAIL | missing_or_small | {name}", file=sys.stderr)
            return 1
        try:
            with Image.open(path) as image:
                image.verify()
            with Image.open(path) as source:
                image = source.convert("RGB")
                if image.width < 1000 or image.height < 650:
                    raise ValueError(f"unexpected dimensions {image.size}")
                sample = image.resize((128, 128))
                stats = ImageStat.Stat(sample)
                mean = sum(stats.mean) / 3
                spread = sum(stats.stddev) / 3
                signature = hashlib.sha256(sample.tobytes()).hexdigest()
                if mean < 3 or mean > 252 or spread < 5:
                    raise ValueError(f"blank/flat image mean={mean:.2f} stddev={spread:.2f}")
                if signature in signatures:
                    raise ValueError("duplicate screenshot")
                signatures.add(signature)
                print(f"VISUAL_QA_PASS | {name} | {image.width}x{image.height} | mean={mean:.2f} | stddev={spread:.2f} | bytes={path.stat().st_size}")
        except Exception as exc:
            print(f"VISUAL_QA_FAIL | {name} | {exc}", file=sys.stderr)
            return 1
    print(f"VISUAL_QA_RESULT | captures={len(REQUIRED)} | blank=0 | duplicates=0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
