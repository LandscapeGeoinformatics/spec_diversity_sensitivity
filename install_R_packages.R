# Installs the R packages used by spectral_diversity_calculation.ipynb.
# Called from the first cell of the notebook; can also be run on its own:
#   Rscript install_R_packages.R
#
# biodivMapR, preprocS2 and spinR are installed from GitHub at the exact versions used in the study.

# GitHub packages: repository and commit (exact version used in the study)
github_packages <- c(
  biodivMapR = "jbferet/biodivMapR@ff54231",              # version 2.4.0
  preprocS2  = "jbferet/preprocS2@9da2126",              # version used in the study
  spinR      = "jbferet/spinR@779b3ad"                   # version used in the study
)

# CRAN packages
cran_packages <- c("remotes", "sf", "terra", "future", "future.apply", "progressr", "IRkernel")

options(repos = c(CRAN = "https://cloud.r-project.org"))
missing_cran <- cran_packages[!vapply(cran_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_cran) > 0) install.packages(missing_cran)

for (pkg in names(github_packages)) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    remotes::install_github(github_packages[[pkg]], upgrade = "never")
  }
}

message("R: ", R.version$major, ".", R.version$minor, " (study: 4.6.1)")
message("biodivMapR: ", as.character(packageVersion("biodivMapR")), " (study: 2.4.0)")
if (packageVersion("biodivMapR") != "2.4.0") {
  stop("biodivMapR 2.4.0 is required. Remove the installed version and run this script again:\n",
       "  remove.packages('biodivMapR')")
}
