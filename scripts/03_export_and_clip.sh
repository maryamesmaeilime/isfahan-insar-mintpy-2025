#!/usr/bin/env bash
# Export MintPy results to GeoTIFF and clip them to the exact polygon.
# Run from the MintPy folder. Usage: bash 03_export_and_clip.sh /path/to/polygon.geojson [out_dir]
set -euo pipefail
POLY="$(realpath "${1:?path to polygon.geojson}")"
OUT="${2:-$HOME/isfahan/figures}"
mkdir -p "$OUT"

save_gdal.py velocity.h5          -o "$OUT/velocity.tif"
save_gdal.py temporalCoherence.h5 -o "$OUT/tempcoh.tif"

cd "$OUT"
gdalwarp -cutline "$POLY" -cutline_srs EPSG:4326 -crop_to_cutline -dstnodata -9999 velocity.tif velocity_polygon.tif
gdalwarp -cutline "$POLY" -cutline_srs EPSG:4326 -crop_to_cutline -dstnodata -9999 tempcoh.tif  tempcoh_polygon.tif

gdalinfo -stats -mm velocity_polygon.tif
