bash
#!/usr/bin/env bash
# Print the polygon extent and the MintPy subset string (S:N,W:E) with a buffer.
# Usage: bash scripts/01_bbox_from_polygon.sh data/polygon.geojson [buffer_deg]
set -euo pipefail
POLY="${1:-data/polygon.geojson}"
BUF="${2:-0.02}"

# ogrinfo prints: Extent: (W, S) - (E, N)
LINE=$(ogrinfo -al -so "$POLY" | grep Extent)
echo "$LINE"
NUMS=$(echo "$LINE" | tr -d '(),' | sed 's/Extent: //; s/ - / /')
read -r W S E N <<< "$NUMS"

python3 - <<PY
W, S, E, N, b = $W, $S, $E, $N, $BUF
print(f"mintpy.subset.lalo = {S-b:.2f}:{N+b:.2f},{W-b:.2f}:{E+b:.2f}")
PY
