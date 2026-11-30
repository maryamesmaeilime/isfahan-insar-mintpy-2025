"""Post-processing: coherence mask, velocity classes, statistics and figures.

Inputs : velocity_polygon.tif, tempcoh_polygon.tif (clipped GeoTIFFs from step 3)
Outputs: results/velocity_stats.csv, figures/velocity_map.png, figures/velocity_hist.png

Sign convention: LOS velocity, positive = toward the satellite, negative = away
(subsidence if motion is mostly vertical).

NOTE ON UNITS: MintPy velocity.h5 is in m/yr and save_gdal.py keeps that unit.
Check with `gdalinfo -stats velocity_polygon.tif` and set UNIT_FACTOR accordingly
(100 if the GeoTIFF is in m/yr, 1 if it is already in cm/yr).

Usage (from the repo root):
    python scripts/04_stats_and_figures.py velocity_polygon.tif tempcoh_polygon.tif
"""
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
import rasterio

NODATA = -9999
COH_THRESHOLD = 0.7
UNIT_FACTOR = 100.0          # m/yr -> cm/yr
CLASSES = [                  # (label, lower, upper) in cm/yr
    ("High subsidence (< -3)", -np.inf, -3.0),
    ("Moderate subsidence (-3 to -1)", -3.0, -1.0),
    ("Stable (-1 to +1)", -1.0, 1.0),
    ("Uplift (> +1)", 1.0, np.inf),
]


def read(path):
    with rasterio.open(path) as src:
        arr = src.read(1).astype("float64")
        nodata = src.nodata if src.nodata is not None else NODATA
        arr[arr == nodata] = np.nan
        return arr, src.bounds


def main(vel_path, coh_path):
    out_res, out_fig = Path("results"), Path("figures")
    out_res.mkdir(exist_ok=True)
    out_fig.mkdir(exist_ok=True)

    vel, bounds = read(vel_path)
    coh, _ = read(coh_path)
    if vel.shape != coh.shape:
        raise SystemExit("Velocity and coherence rasters have different shapes; re-run the clip step.")

    vel = vel * UNIT_FACTOR
    valid = np.isfinite(vel)
    good = valid & np.isfinite(coh) & (coh >= COH_THRESHOLD)
    if not good.any():
        raise SystemExit("No pixels pass the coherence threshold; lower COH_THRESHOLD or check inputs.")
    v = vel[good]

    rows = [
        ("pixels_total_in_polygon", int(valid.sum())),
        (f"pixels_coherence>={COH_THRESHOLD}", int(good.sum())),
        ("share_kept_%", round(100 * good.sum() / max(valid.sum(), 1), 1)),
        ("mean_cm_yr", round(float(np.mean(v)), 2)),
        ("median_cm_yr", round(float(np.median(v)), 2)),
        ("std_cm_yr", round(float(np.std(v)), 2)),
        ("min_cm_yr", round(float(np.min(v)), 2)),
        ("max_cm_yr", round(float(np.max(v)), 2)),
        ("coherence_weighted_mean_cm_yr", round(float(np.average(v, weights=coh[good])), 2)),
    ]
    for label, lo, hi in CLASSES:
        share = 100 * np.sum((v > lo) & (v <= hi)) / v.size
        rows.append((f"area_share_{label}_%", round(float(share), 1)))

    df = pd.DataFrame(rows, columns=["metric", "value"])
    df.to_csv(out_res / "velocity_stats.csv", index=False)
    print(df.to_string(index=False))

    # Map (symmetric colour scale, masked pixels left blank)
    masked = np.where(good, vel, np.nan)
    lim = np.nanpercentile(np.abs(masked), 98)
    fig, ax = plt.subplots(figsize=(7, 6))
    im = ax.imshow(masked, cmap="RdBu", vmin=-lim, vmax=lim,
                   extent=(bounds.left, bounds.right, bounds.bottom, bounds.top))
    ax.set_title(f"LOS velocity (cm/yr), coherence >= {COH_THRESHOLD}")
    ax.set_xlabel("Longitude")
    ax.set_ylabel("Latitude")
    fig.colorbar(im, ax=ax, label="cm/yr (negative = away from satellite)")
    fig.tight_layout()
    fig.savefig(out_fig / "velocity_map.png", dpi=200)
    plt.close(fig)

    # Histogram
    fig, ax = plt.subplots(figsize=(6, 4))
    ax.hist(v, bins=60, color="steelblue")
    ax.axvline(np.median(v), color="k", ls="--", label=f"median {np.median(v):.2f}")
    ax.set_xlabel("LOS velocity (cm/yr)")
    ax.set_ylabel("Pixels")
    ax.legend()
    fig.tight_layout()
    fig.savefig(out_fig / "velocity_hist.png", dpi=200)
    plt.close(fig)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2])
