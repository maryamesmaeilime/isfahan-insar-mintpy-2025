#!/usr/bin/env bash
# Usage: bash /path/to/repo/scripts/03_export_and_clip.sh polygon.geojson [out_dir]
set -euo pipefail

POLY="${1:?Supply the path to the EPSG:4326 polygon GeoJSON.}"
OUT="${2:-$HOME/Isfahan/figures}"

mkdir -p "$OUT"

save_gdal.py velocity.h5 -d velocity -o "$OUT/velocity.tif"
save_gdal.py temporalCoherence.h5 -o "$OUT/tempcoh.tif"

gdalwarp -overwrite -cutline "$POLY" -cutline_srs EPSG:4326 \
  -crop_to_cutline -dstnodata -9999 \
  "$OUT/velocity.tif" "$OUT/velocity_polygon.tif"

gdalwarp -overwrite -cutline "$POLY" -cutline_srs EPSG:4326 \
  -crop_to_cutline -dstnodata -9999 \
  "$OUT/tempcoh.tif" "$OUT/tempcoh_polygon.tif"

echo "Unmasked velocity statistics, in the exported raster's units:"
gdalinfo -stats -mm "$OUT/velocity_polygon.tif"
