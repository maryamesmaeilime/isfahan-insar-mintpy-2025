# Sentinel-1 InSAR ground-motion screening in Isfahan

This project uses Sentinel-1 interferograms processed by ASF HyP3 and a
small-baseline time-series workflow in MintPy to examine line-of-sight (LOS)
ground motion in Isfahan, Iran. The workflow includes interferogram network
checks, temporal coherence masking for display, and GeoTIFF export for QGIS.

![Temporal coherence-masked LOS velocity map of Isfahan](figures/velocity_masked.png)

*Exploratory LOS velocity (cm/year) relative to the Sofeh reference pixel.
MintPy's temporal coherence mask was applied to this figure. Negative values
indicate motion away from the satellite, not necessarily vertical subsidence.*


## Key results

- In the **clipped velocity raster**, LOS velocity ranges from **−11.7 to
  +7.2 cm/year**, with a mean of **−3.9 cm/year** and a standard deviation of
  **2.3 cm/year**. These statistics describe all valid pixels in the clipped
  raster; **they do not use the temporal coherence mask** shown in the figure.
- The velocity map shows a broad negative LOS signal in the north and smaller
  negative patches in the centre-west. These are candidates for follow-up,
  not confirmed ground deformation.
- The interferogram network is not fully connected, so the full-stack
  velocity is exploratory. The scene-wide mean is relative to Sofeh and
  should not be interpreted as a regional subsidence rate.
- Velocities are estimated from a short, partly disconnected record, so they are indicative only (see Limitations).

<p align="center">
  <img src="figures/velocity.png" width="800" alt="MintPy velocity, velocity uncertainty, intercept and residue">
</p>
<p align="center"><em>MintPy outputs: velocity (m/yr), velocity standard deviation, intercept, intercept standard deviation and residue.</em></p>

## Data

| Item | Description |
|---|---|
| Input | Sentinel-1A ascending interferograms from ASF HyP3 |
| Input date range | 18 January 2025 to 13 January 2026 |
| Interferograms | 18 input pairs, each with a 12-day separation |
| Processing grid | 80 m pixel spacing, WGS 84 / UTM zone 39N |
| Reference | Sofeh reference pixel; stability not independently verified |
| Tropospheric correction | Not applied |

Contains modified Copernicus Sentinel data 2025, processed by ASF HyP3 (https://hyp3-docs.asf.alaska.edu/).
The raw HyP3 products and MintPy `.h5` files are not stored here because of their size.

### Interferogram network and coherence

![Interferogram network](figures/Network.png)
![Interferogram coherence matrix](figures/coherence_matrix.png)

High spatial coherence within individual interferograms does not connect
acquisition dates across gaps. For quantitative cumulative displacement,
compare two dates within the same verified connected component. The input
date range above describes the dataset, not a continuously connected
measurement interval.

### Temporal coherence masking

MintPy generated `temporalCoherence.h5` and a binary mask,
`maskTempCoh.h5`. The installed MintPy configuration lists **0.4** as the
default minimum temporal coherence; the cutoff used in the original run
has not been independently verified.

The velocity PNG uses the saved mask explicitly:

```bash
view.py velocity.h5 velocity -u cm -m maskTempCoh.h5 --save -o velocity_masked.png
```

This masks the **display only**. The velocity GeoTIFF was clipped to the
study polygon but was not coherence-masked. The reported statistics are
from that unmasked GeoTIFF. High temporal coherence indicates a more
consistent time-series solution, not proof that a pixel is stationary.
## Method

1. **Study area and subset.** The study-area polygon (QGIS, EPSG:4326) was converted to a bounding box plus a 0.02° buffer (`scripts/01_bbox_from_polygon.sh`). The processed scene is about 84 × 62 km, with 80 m pixels in WGS 84 / UTM zone 39N.
2. **Data and loading.** 23 Sentinel-1A acquisitions (ascending, path 28, frame 102) from 18 Jan 2025 to 13 Jan 2026 and 18 ASF HyP3 interferograms (all 12-day pairs) were loaded with a spatial subset (`config/isfahan.txt`).
3. **Quality checks.** Network, pair coherence (0.79 to 0.98), perpendicular baselines and residual RMS (1.7 to 11.9 mm, mean about 5 mm) were inspected. The network was found to be only partly connected (see Limitations).
4. **Time-series processing.** The `smallbaselineApp.py` workflow was run: network inversion, reference point at **[32.60, 51.62]** (Sofeh mountain]), DEM error correction and velocity estimation. Tropospheric correction was **not** applied.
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

- **Incomplete interferogram network.** All available Sentinel-1 acquisitions were used, but only 12-day pairs could be formed and the network is not fully connected. Five separate groups exist; only the chain from 10 August 2025 to 13 January 2026 (14 dates, about 5 months) is continuous. Earlier dates are not tied to it by measured pairs, so velocities are indicative and seasonal effects cannot be separated.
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
