# Spectral alpha-diversity calculation with biodivMapR
# Same code as spectral_diversity_calculation.ipynb, as a plain R script (e.g. for RStudio).
# Run from the repository folder or from R_notebooks/, with the Zenodo data in Data/Input/spectral_diversity/
# (in RStudio: Session > Set Working Directory > To Source File Location).
# Edit only section 2 to choose the calculation.


# 1. Install and load packages ------------------------------------------------
# Work from the repository root (this notebook is in R_notebooks/)
if (basename(getwd()) == "R_notebooks") setwd("..")

source("install_R_packages.R")

suppressPackageStartupMessages({
  library(biodivMapR); library(preprocS2); library(spinR); library(sf)
  library(future); library(future.apply); library(parallel); library(progressr); library(terra)
})

# 2. Choose the calculation ---------------------------------------------------
siteName    <- "Otepaa"      # "Otepaa" or "Soomaa"
mask_type   <- "full_scene"  # "full_scene", "forest_masked" or "buffered_masked"
nb_clusters <- 20            # 20, 40, 60, 100, 200, 500 or 1000
window_size <- 3             # moving-window size in pixels: 3 or 9

# 3. Fixed settings -----------------------------------------------------------
cellsize <- 2000   # tile size in metres

# CPU cores: all but one, at most 18. The number of cores does not change the method.
nbCPU <- max(1, min(18, parallel::detectCores() - 1))

options(fundiversity.memoise = FALSE)
options <- list(moving_window = TRUE,
                alpha_metrics = "shannon",
                beta_metrics = FALSE,
                nb_samples_alpha = 100000,
                nb_iter = 2,
                nb_clusters = nb_clusters,
                pcelim = 0.02,
                mosaic_output = TRUE)

input_dir   <- "Data/Input/spectral_diversity"
output_root <- "Data/Output/spectral_diversity/reproduced"
message("CPU cores: ", nbCPU)

# 4. Check the input data -----------------------------------------------------
input_files <- paste0(rep(c("Otepaa", "Soomaa"), each = 3), "_",
                      c("full_scene", "forest_masked", "buffered_masked"), ".tif")
missing <- input_files[!file.exists(file.path(input_dir, input_files))]
if (length(missing) > 0) {
  stop("Input files not found in ", normalizePath(input_dir, mustWork = FALSE), ":\n  ",
       paste(missing, collapse = "\n  "),
       "\nDownload the data from Zenodo and extract it into the repository folder (see README).")
}
message("All ", length(input_files), " input files found")

# 5. Read the input composite -------------------------------------------------
img_path <- file.path(input_dir, paste0(siteName, "_", mask_type, ".tif"))
if (!file.exists(img_path)) stop("Input image not found: ", img_path)
img_rast <- terra::rast(img_path)

# The composite must have these 12 bands in this order
expected_bands <- c("B01", "B02", "B03", "B04", "B05", "B06",
                    "B07", "B08", "B8A", "B09", "B11", "B12")
if (terra::nlyr(img_rast) != length(expected_bands)) stop("Expected a 12-band Sentinel-2 composite: ", img_path)
names(img_rast) <- expected_bands

output_dir <- file.path(output_root, paste0(siteName, "_", mask_type, "_k", nb_clusters, "_w", window_size))
# A new calculation needs an empty folder: an earlier clustering result in it would be reused
if (dir.exists(output_dir) && length(list.files(output_dir, all.files = TRUE, no.. = TRUE)) > 0L) {
  stop("Output folder is not empty: ", output_dir,
       "\nMove the previous results or change the settings before running again.")
}
dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

# 6. Tiling grid --------------------------------------------------------------
img_ext <- get_raster_extent(img_rast)
aoi_path <- file.path(output_dir, "aoi.gpkg")
terra::writeVector(x = img_ext, filename = aoi_path, overwrite = TRUE)

path_grid <- get_grid_aoi(aoi_path = aoi_path, cellsize = cellsize,
                          output_dir = output_dir, crs_target = terra::crs(img_rast))
plots <- path_grid$plots
message(length(plots), " tiles")

# 7. Write the ten spectral bands for each tile -------------------------------
output_dir_bands <- file.path(output_dir, "spectral_bands")
dir.create(output_dir_bands, showWarnings = FALSE, recursive = TRUE)

bands_to_use <- c("B02", "B03", "B04", "B05", "B06", "B07", "B08", "B8A", "B11", "B12")
img_rast_10 <- img_rast[[bands_to_use]]

for (plot_id in names(plots)) {
  band_crop <- terra::crop(img_rast_10, plots[[plot_id]])
  for (band in bands_to_use) {
    terra::writeRaster(band_crop[[band]], overwrite = TRUE,
                       filename = file.path(output_dir_bands, paste0(siteName, "_", plot_id, "_", band, ".tiff")))
  }
}
message("Bands written")

# 8. Masks that keep all valid pixels -----------------------------------------
mask_dir <- file.path(output_dir, "SI_mask")
dir.create(mask_dir, showWarnings = FALSE, recursive = TRUE)

for (tile in names(plots)) {
  f <- list.files(output_dir_bands, pattern = paste0("_", tile, "_"), full.names = TRUE)[1]
  if (!is.na(f)) {
    r <- terra::rast(f)
    terra::writeRaster(1 + 0 * r[[1]], file.path(mask_dir, sprintf("mask_%s_IQR.tiff", tile)), overwrite = TRUE)
  }
}

# 9. Calculate spectral α-diversity -------------------------------------------
output_biodivMapR <- file.path(output_dir, "biodivMapR_bands")
dir.create(output_biodivMapR, showWarnings = FALSE, recursive = TRUE)

mosaic_path <- biodivMapR_full_tiles(feature_dir = output_dir_bands,
                                     list_features = bands_to_use,
                                     output_dir = output_biodivMapR,
                                     window_size = window_size,
                                     mask_dir = mask_dir,
                                     plots = plots,
                                     nbCPU = nbCPU,
                                     options = options)
message("Finished: ", output_biodivMapR)

# 10. Result ------------------------------------------------------------------
shannon <- list.files(output_biodivMapR, pattern = "shannon_mean_mosaic", recursive = TRUE, full.names = TRUE)[1]
h <- terra::rast(shannon)
print(shannon)
print(terra::global(h, c("mean", "min", "max"), na.rm = TRUE))
terra::plot(h, main = sprintf("%s, %s, k = %d, %d × %d window", siteName, mask_type, nb_clusters, window_size, window_size))

# Software versions -----------------------------------------------------------
sessionInfo()
