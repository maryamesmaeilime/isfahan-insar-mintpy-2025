# Ground movement in Isfahan from Sentinel-1 InSAR (MintPy)

Small-baseline InSAR time-series analysis of line-of-sight (LOS) ground motion over
[AREA NAME, e.g. Isfahan city / Isfahan plain], Iran, from **30 January 2025 to 1 January 2026**,
using Sentinel-1 interferograms from ASF HyP3 and [MintPy](https://github.com/insarlab/MintPy).
The repository contains the full, reproducible workflow plus a Python post-processing step
(coherence masking, velocity classes, statistics).

<p align="center">
  <img src="figures/velocity_map.png" width="520" alt="LOS velocity map, Isfahan">
</p>

## Key results

> Fill in after running `scripts/04_stats_and_figures.py` (see `results/velocity_stats.csv`).

- Median LOS velocity inside the study polygon: **[X] cm/yr**; coherence-weighted mean: **[X] cm/yr**.
- **[X] %** of coherent pixels move away from the satellite by more than 1 cm/yr; **[X] %** by more than 3 cm/yr.
- Strongest signal in **[district / area]**, up to **[X] cm/yr**.

## Data

| Item | Value |
|---|---|
| Satellite | Sentinel-1 [A/B/C], [ascending/descending], track/path [N] |
| Period | 30 Jan 2025 to 1 Jan 2026 |
| Interferograms | [N] pairs, [N] acquisition dates |
| Processing | ASF HyP3 InSAR, [pixel spacing, e.g. 80 m] |
| Software | MintPy [version], GDAL, rasterio, Python [version] |

Contains modified Copernicus Sentinel data 2025, processed by ASF HyP3 (https://hyp3-docs.asf.alaska.edu/).
The raw HyP3 products and MintPy `.h5` files are not stored here because of their size.

## Method

1. Polygon of the study area (QGIS, EPSG:4326) converted to a bounding box plus 0.02° buffer (`scripts/01_bbox_from_polygon.sh`).
2. HyP3 products loaded with a subset (`config/isfahan.txt`), network and coherence checked.
3. Full `smallbaselineApp.py` workflow: network inversion, reference point at **[lat, lon]** (stable, coherent area: [reason]), DEM error correction, velocity estimation. Tropospheric correction was **not** applied.
4. Velocity and temporal coherence exported to GeoTIFF and clipped to the polygon (`scripts/03_export_and_clip.sh`).
5. Pixels with temporal coherence below **0.7** masked; statistics, velocity classes and figures produced in Python (`scripts/04_stats_and_figures.py`).

## Reproduce

```bash
conda env create -f environment.yml && conda activate mintpy

# 1. bounding box -> paste into config/isfahan.txt
bash scripts/01_bbox_from_polygon.sh data/polygon.geojson

# 2. unzip HyP3 products, then load + run MintPy (from your MintPy working folder)
cd ~/isfahan/hyp3 && for f in *.zip; do unzip -n "$f"; done
cd ~/isfahan/mintpy && bash /path/to/repo/scripts/02_run_mintpy.sh isfahan.txt

# 3. export + clip
bash /path/to/repo/scripts/03_export_and_clip.sh /path/to/repo/data/polygon.geojson

# 4. statistics and figures (run from the repo root)
python scripts/04_stats_and_figures.py velocity_polygon.tif tempcoh_polygon.tif
```

## Interpreting the results

- Velocity is along the **line of sight**: positive = toward the satellite, negative = away from it.
  If motion is mostly vertical, negative values indicate subsidence, but LOS is not vertical displacement
  (a single orbit direction cannot separate vertical from east-west motion).
- Velocity is **relative to the reference point**, so the choice of reference affects absolute values.
- Pixels with low temporal coherence are masked and should not be interpreted.

## Limitations

- **Incomplete interferogram network.** All available Sentinel-1 acquisitions for the area were used, but the network is not fully connected: the first acquisitions (January to about mid-2025) form isolated pairs with no link to the later data. Displacements for those dates are therefore not tied to the rest of the time series, and results are most reliable for the connected period (about [month] 2025 to 1 January 2026).
- **Single orbit direction.** Results are line-of-sight (LOS) only, with no vertical/east-west decomposition, so LOS values cannot be read directly as vertical displacement.
- **No tropospheric correction.** Atmospheric delay may remain in the time series, so large smooth patterns (for example the broad negative area in the north) may be atmospheric or orbital rather than ground motion.
- **Reference-point dependence.** All values are relative to one reference pixel, and its sensitivity has not yet been quantified (a second reference point has not been tested). A small local anomaly was visible near the reference pixel in the cumulative displacement map.
- **No independent validation.** Results have not been compared with GNSS, levelling or published subsidence rates.
- **Short record.** The connected period is under one year, so seasonal signals (for example groundwater use or atmospheric effects) cannot be separated from long-term trends, and velocities should be treated as indicative.

## Possible next steps

- Add the opposite orbit direction and decompose LOS into vertical and east-west components.
- Apply tropospheric correction (ERA5) and compare.
- Compare with Sentinel-2 vegetation indices (NDVI).

## Repository structure

```
config/      MintPy template
scripts/     workflow scripts (bash) and post-processing (Python)
data/        polygon of the study area (small files only)
results/     statistics table (and clipped GeoTIFFs if small)
figures/     maps and plots
```

## License and contact

Code: MIT License. Author: Maryam, PhD candidate, Earth and Planetary Science, University of Florence.
[LinkedIn / email]
