# ==============================================================================
# Package setup for the ChatGPT p-hack simulation
# ==============================================================================
# Source this file before running the notebook/helper code. It installs missing
# packages and loads packages that the notebook calls directly.
# ==============================================================================

project_r_lib <- if (exists("DRIVE_BASE", inherits = TRUE)) {
  file.path(DRIVE_BASE, "r-library")
} else {
  file.path(getwd(), "r-library")
}

dir.create(project_r_lib, recursive = TRUE, showWarnings = FALSE)
.libPaths(unique(c(project_r_lib, .libPaths())))

cat("Using R package library:", project_r_lib, "\n")
cat("Current .libPaths():", paste(.libPaths(), collapse = " | "), "\n")

ensure_packages <- function(packages,
                            repos = "https://cloud.r-project.org",
                            lib = project_r_lib) {
  installed <- row.names(installed.packages(lib.loc = lib))
  missing_packages <- setdiff(packages, installed)

  if (length(missing_packages) > 0) {
    cat("Installing missing package(s) into fixed project library:",
        paste(missing_packages, collapse = ", "), "\n")
    install.packages(missing_packages, repos = repos, lib = lib)
  } else {
    cat("All required packages already found in fixed project library.\n")
  }

  invisible(TRUE)
}

required_packages <- c(
  "httr2",
  "jsonlite",
  "WRS2",
  "pbapply",
  "openxlsx",
  "writexl",
  "zip"
)

ensure_packages(required_packages)

library(httr2, lib.loc = project_r_lib)
library(jsonlite, lib.loc = project_r_lib)

cat("Package setup complete.\n")
cat("WRS2 available for Yuen tests:",
    requireNamespace("WRS2", quietly = TRUE, lib.loc = project_r_lib), "\n")
