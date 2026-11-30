#!/usr/bin/env bash
# Usage: bash scripts/01_bbox_from_polygon.sh data/polygon.geojson [buffer_deg]
set -euo pipefail

POLY="${1:-data/polygon.geojson}"
BUF="${2:-0.02}"

EXTENT=$(ogrinfo -al -so "$POLY" | grep 'Extent:')
printf '%s\n' "$EXTENT"

python3 - "$EXTENT" "$BUF" <<'PY'
import math
import re
import sys

extent, buffer = sys.argv[1:]
match = re.fullmatch(
    r"\s*Extent:\s*\(([^,]+),\s*([^)]+)\)\s*-\s*\(([^,]+),\s*([^)]+)\)\s*",
    extent,
)
if not match:
    raise SystemExit("Expected one extent. Use a single-layer EPSG:4326 polygon file.")

w, s, e, n = map(float, match.groups())
b = float(buffer)
if not math.isfinite(b) or b < 0:
    raise SystemExit("Buffer must be a finite, nonnegative number.")
if not (-180 <= w <= e <= 180 and -90 <= s <= n <= 90):
    raise SystemExit("Bounds are outside the expected longitude/latitude range.")

south = math.floor((s - b) * 100) / 100
north = math.ceil((n + b) * 100) / 100
west = math.floor((w - b) * 100) / 100
east = math.ceil((e + b) * 100) / 100

print(f"mintpy.subset.lalo = {south:.2f}:{north:.2f},{west:.2f}:{east:.2f}")
PY
