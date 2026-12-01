Isfahan InSAR (MintPy) – reproducible Sentinel-1 time-series workflow … (MIT licence, DOI 10.5281/zenodo.xxxxxxx)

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


- In the clipped velocity raster, LOS velocity ranges from −11.7 to +7.2 cm/year, with a mean of −3.9 cm/year and a standard deviation of 2.3 cm/year. These statistics describe all valid pixels in the clipped raster; they do not use the temporal coherence mask shown in the figure.
- The velocity map shows a broad negative LOS signal in the north and smaller negative patches in the centre-west. These are candidates for follow-up, not confirmed ground deformation.
- The interferogram network is not fully connected and the record is short, so the full-stack velocity is exploratory and indicative only (see Limitations). The scene-wide mean is relative to Sofeh and should not be interpreted as a regional subsidence rate.
  
<p align="center">
  <img src="figures/velocity.png" width="800" alt="MintPy velocity, velocity uncertainty, intercept and residue">
</p>
<p align="center"><em>MintPy outputs: velocity (m/yr), velocity standard deviation, intercept, intercept standard deviation and residue.</em></p>

## Data

| Item | Description |
|---|---|
| Input | Sentinel-1A ascending interferograms from ASF HyP3 (path 28, frame 102, IW) |
| Input date range | 18 January 2025 to 13 January 2026 (23 acquisitions) |
| Interferograms | 18 input pairs, each with a 12-day separation |
| Pair quality | spatial coherence about 0.79 to 0.98; perpendicular baselines about -138 to +220 m; residual RMS 1.7 to 11.9 mm (mean about 5 mm) |
| Processing grid | 80 m pixel spacing, WGS 84 / UTM zone 39N |
| Reference | Sofeh reference pixel; stability not independently verified |
| Tropospheric correction | Not applied |
| Software | MintPy 1.6.4, GDAL , rasterio , Python 3.14.10 |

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

## Workflow

1. Define the study polygon in QGIS and compute a rectangular loading subset
   with `scripts/01_bbox_from_polygon.sh`.
2. Download the processed ASF HyP3 interferograms, extract the products,
   and update the input paths in `config/isfahan.txt`.
3. Load the interferograms and inspect the network, pair coherence,
   perpendicular baselines, and reference location. Run the MintPy
   time-series workflow using `scripts/02_run_mintpy.sh`.
4. Plot the masked velocity figure from the MintPy working directory using
   the command above.
5. Export velocity and temporal coherence to GeoTIFF and clip both to the
   study polygon using `scripts/03_export_and_clip.sh`.
6. Use `scripts/04_stats_and_figures.py` for optional masked statistics and
   velocity classes. Those results are separate from the unmasked statistics
   reported here.

## Reproduce

From the repository root, create and activate the environment:

```bash
conda env create -f environment.yml
conda activate mintpy
# 1. bounding box -> paste into config/isfahan.txt
bash scripts/01_bbox_from_polygon.sh data/polygon.geojson

# 2. from your MintPy working folder: load, inspect, then run
bash /path/to/repo/scripts/02_run_mintpy.sh isfahan.txt

# 3. from the same folder: masked velocity figure
view.py velocity.h5 velocity -u cm -m maskTempCoh.h5 --save -o velocity_masked.png

# 4. export + clip
bash /path/to/repo/scripts/03_export_and_clip.sh /path/to/repo/data/polygon.geojson

# 5. optional masked statistics (from the repo root)
python scripts/04_stats_and_figures.py ~/Isfahan/figures/velocity_polygon.tif ~/Isfahan/figures/tempcoh_polygon.tif
```

Run the workflow with the processed HyP3 products, not the original
Sentinel-1 SLC ZIPs. Large input ZIPs and intermediate MintPy HDF5 files
are not included in this repository.

## Limitations

- **Network gaps:** Interferograms do not independently constrain
  displacement between disconnected date groups. Temporal coherence
  masking does not resolve this.
- **Single viewing geometry:** LOS measurements do not separate vertical
  and horizontal motion.
- **Atmospheric effects:** No tropospheric correction was applied. Broad,
  smooth patterns may include atmospheric or orbital effects.
- **Reference and validation:** Results are relative to Sofeh. Reference
  sensitivity has not been tested, and the results have not been validated
  with GNSS or levelling.
  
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
- LinkedIn: [Maryam Esmaeili](https://www.linkedin.com/in/maryam-esmaeili-6753b6328/)
- Email: [maryam.esmaeili@unifi.it](mailto:maryam.esmaeili@unifi.it)



