# Code supplement: Forty-two answers to one question: how reliably does spectral diversity reflect tree species diversity?

This repository contains the R and Python notebooks used to calculate spectral α-diversity (Shannon H′) maps
from Sentinel-2 composites with biodivMapR, derive inventory-based tree species diversity for the validation
stands, and produce the analyses and figures of the article.

## Repository structure

| File | Description |
|---|---|
| `R_notebooks/00_spectral_diversity_calculation` (`.ipynb`, `.R`) | Calculates a spectral α-diversity (Shannon H′) map with biodivMapR for a chosen site, masking approach, number of clusters and window size |
| `Python_notebooks/01_inventory_diversity_calculation.ipynb` | Selects the validation stands and calculates inventory-based H′ from the Estonian Forest Registry |
| `Python_notebooks/02_mean_spectral_diversity_analysis.ipynb` | Mean spectral H′ of all maps and run-to-run variation (Figure 3) |
| `Python_notebooks/03_validation_analysis.ipynb` | Correlation between spectral and inventory-based H′ of the validation stands (Figure 4) |
| `Python_notebooks/figure_style.py` | Figure style used by notebooks 02 and 03 |
| `requirements.txt`, `environment.yml`, `install_R_packages.R` | Python and R packages (R 4.6.1, biodivMapR 2.4.0) |

## Usage

```
pip install -r requirements.txt
Rscript install_R_packages.R
Rscript -e "IRkernel::installspec()"
```

With conda/micromamba, create the Python environment with `micromamba env create -f environment.yml` instead of
the first command. Then start `jupyter lab` in this folder and run the notebooks.

The input and output data are available on Zenodo:

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25787472.svg)](https://doi.org/10.5281/zenodo.25787472). 

Extract the zip files directly into this folder.

| Zip file | Needed for |
|---|---|
| `spectral_diversity_inputs.zip` | 00 |
| `validation_inputs.zip` | 01 |
| `spectral_diversity_maps.zip` | 02, 03 |
| `run_to_run_variation.zip` | 02 |
| `validation_outputs.zip` | 03 (output of 01) |
