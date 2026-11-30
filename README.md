# Ground movement in Isfahan from Sentinel-1 InSAR (MintPy)

Small-baseline InSAR time-series analysis of line-of-sight (LOS) ground motion over
Isfahan city and its surroundings, Iran, from **30 January 2025 to 1 January 2026**,
using Sentinel-1 interferograms from ASF HyP3 and [MintPy](https://github.com/insarlab/MintPy).
The repository contains the full, reproducible workflow plus a Python post-processing step
(coherence masking, velocity classes, statistics).

<p align="center">
  <img src="figures/Cumulative_Displacement_Map.png" width="620" alt="Cumulative LOS displacement, 30 Jan 2025 to 1 Jan 2026">
</p>
<p align="center"><em>Cumulative LOS displacement (cm) from 30 Jan 2025 to 1 Jan 2026, relative to the reference pixel (black square). Negative = away from the satellite.</em></p>


## Key results

- Over the processed scene (about 84 × 62 km, 80 m pixels), LOS velocity relative to the reference pixel ranges from **-11.7 to +7.2 cm/yr**, with a mean of **-3.9 cm/yr** and a standard deviation of **2.3 cm/yr** (all valid pixels, no coherence mask applied to these statistics).
- The strongest negative (away-from-satellite) signal is a broad, smooth area in the **north** of the scene, with smaller negative patches in the centre-west. Positive values dominate the **southern mountainous areas** and parts of the east.
- Because velocities are relative to one reference pixel, the scene-wide negative mean mainly reflects the reference choice and possible atmospheric/orbital contributions (no tropospheric correction applied); it is **not** interpreted as regional subsidence.
- Velocities are estimated from a short, partly disconnected record, so they are indicative only (see Limitations).

<p align="center">
  <img src="figures/velocity.png" width="800" alt="MintPy velocity, velocity uncertainty, intercept and residue">
</p>
<p align="center"><em>MintPy outputs: velocity (m/yr), velocity standard deviation, intercept, intercept standard deviation and residue.</em></p>

## Data

| Item | Value |
|---|---|
| Satellite | Sentinel-1A (C-band), ascending, path (relative orbit) 28, frame 102 |
| Period | 30 Jan 2025 to 1 Jan 2026 |
| Acquisitions | 21 dates |
| Interferograms | 18 pairs (from `info.py inputs/ifgramStack.h5`) |
| Pixel spacing / CRS | 80 m, WGS 84 / UTM zone 39N (EPSG:32639) |
| Area | about 84 × 62 km around Isfahan |
| Perpendicular baselines | about -185 to +125 m |
| Spatial coherence of pairs | about 0.8 to 0.97 |
| Processing | ASF HyP3 InSAR, [pixel spacing, e.g. 80 m] |
| Software | MintPy 1.6.4, GDAL, rasterio, Python 3.14.10 |

Contains modified Copernicus Sentinel data 2025, processed by ASF HyP3 (https://hyp3-docs.asf.alaska.edu/).
The raw HyP3 products and MintPy `.h5` files are not stored here because of their size.

### Network and coherence quality

<p align="center">
  <img src="figures/Network.png" width="420" alt="Interferogram network">
  <img src="figures/coherence_matrix.png" width="360" alt="Coherence matrix">
</p>

Spatial coherence is high for nearly all pairs. The network is **not fully connected** in the first part of 2025 (see Limitations).

## Method

1. **Study area and subset.** The study-area polygon (QGIS, EPSG:4326) was converted to a bounding box plus a 0.02° buffer (`scripts/01_bbox_from_polygon.sh`). The processed scene is about 84 × 62 km, with 80 m pixels in WGS 84 / UTM zone 39N.
2. **Data and loading.** 23 Sentinel-1A acquisitions (ascending, path 28, frame 102) from 18 Jan 2025 to 13 Jan 2026 and 18 ASF HyP3 interferograms (all 12-day pairs) were loaded with a spatial subset (`config/isfahan.txt`).
3. **Quality checks.** Network, pair coherence (0.79 to 0.98), perpendicular baselines and residual RMS (1.7 to 11.9 mm, mean about 5 mm) were inspected. The network was found to be only partly connected (see Limitations).
4. **Time-series processing.** The `smallbaselineApp.py` workflow was run: network inversion, reference point at **[lat, lon]** (chosen because [reason]), DEM error correction and velocity estimation. Tropospheric correction was **not** applied.
5. **Export and clipping.** Velocity and temporal coherence were exported to GeoTIFF and clipped to the polygon (`scripts/03_export_and_clip.sh`).
6. **Statistics.** Summary statistics of the clipped velocity raster were computed with `gdalinfo -stats` (m/yr converted to cm/yr). These statistics are **not** coherence-masked. `scripts/04_stats_and_figures.py` is provided as an optional extension for masked statistics, velocity classes and figures.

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

- **Sign convention.** Velocity and displacement are along the **line of sight (LOS)**: positive = toward the satellite, negative = away from it. If motion is mostly vertical, negative values indicate subsidence, but LOS is not vertical displacement: a single (ascending) orbit direction cannot separate vertical from east-west motion.
- **Relative values.** All values are relative to one **reference pixel**, so the choice of reference shifts absolute values. The scene-wide mean of -3.9 cm/yr should therefore not be read as regional subsidence; a small local anomaly near the reference pixel and atmospheric or orbital contributions may contribute to it.
- **Masking.** Pixels with low temporal coherence should not be interpreted. Statistics quoted in Key results are computed over all valid pixels in the clipped raster and are **not** coherence-masked; maps are shown [with / without] a coherence mask.
- **Noise level.** Residual RMS of the time series is about 5 mm on average (up to about 12 mm on single dates), so centimetre-scale signals are above the noise, while millimetre-scale differences are not reliable.
- **Pattern size.** Large, smooth patterns (such as the broad negative area in the north) can be atmospheric or orbital in origin, because no tropospheric correction was applied. Small, sharp patterns on mountains often reflect noise (high velocity uncertainty and residue).
- **Short record.** Velocities come from a partly disconnected network, with a continuous chain of only about 5 months (10 Aug 2025 to 13 Jan 2026), so they are indicative rates and may include seasonal effects.

## Limitations

- **Incomplete interferogram network.** All available Sentinel-1 acquisitions for the area were used, but the network is not fully connected: the first acquisitions (January to about mid-2025) form isolated pairs with no link to the later data. Displacements for those dates are therefore not tied to the rest of the time series, and results are most reliable for the connected period (about [month] 2025 to 1 January 2026).
- **Single orbit direction.** Results are line-of-sight (LOS) only, with no vertical/east-west decomposition, so LOS values cannot be read directly as vertical displacement.
- **No tropospheric correction.** Atmospheric delay may remain in the time series, so large smooth patterns (for example the broad negative area in the north) may be atmospheric or orbital rather than ground motion.
- **Reference-point dependence.** All values are relative to one reference pixel, and its sensitivity has not yet been quantified (a second reference point has not been tested). A small local anomaly is visible near the reference pixel in the cumulative displacement map.
- **No independent validation.** Results have not been compared with GNSS, levelling or published subsidence rates.
- **Short record.** The connected period is under one year, so seasonal signals (for example groundwater use or atmospheric effects) cannot be separated from long-term trends, and velocities should be treated as indicative.

## Possible next steps

- Add the opposite orbit direction and decompose LOS into vertical and east-west components.
- Apply tropospheric correction (ERA5) and compare.
- Test a second reference point and report the difference.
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
- LinkedIn: [maryam-esmaeili](https://www.linkedin.com/in/maryam-esmaeili-6753b6328/)
- Email: [maryam.esmaeili@unifi.it](mailto:maryam.esmaeili@unifi.it)


Satellite, orbit direction and track: it's in the HyP3 file names, or info.py inputs/ifgramStack.h5.
Number of interferograms: also from info.py.
Reference point lat/lon and the reason you chose it.
[month] of the first connected date, and the [X] values from velocity_stats.csv. Or delete that last Key results bullet if you don't run script 04 before you apply.
