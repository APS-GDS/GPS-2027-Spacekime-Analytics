#!/usr/bin/env Rscript
# =============================================================================
# APS-GDS / GPS-2027 tutorial (Spacekime/TCIU) -- R package provisioning.
#
# - Idempotent: already-installed packages are skipped.
# - Prefers Posit Package Manager (P3M) Linux BINARY packages (minutes, not
#   hours). Source compilation is the automatic fallback.
# - Re-run any time:  Rscript setup/install-packages.R
# - When you add a new notebook to notebooks/, add its packages to `pkgs`.
# =============================================================================

# ---- 0. Make sure we get Linux binaries (P3M) -------------------------------
os_codename <- NULL
if (file.exists("/etc/os-release")) {
    release_lines <- readLines("/etc/os-release", warn = FALSE)
    hit <- grep("^VERSION_CODENAME=", release_lines, value = TRUE)
    if (length(hit) == 1L) os_codename <- sub("^VERSION_CODENAME=", "", hit)
}
current_repos <- unlist(getOption("repos"))
using_p3m <- any(grepl("packagemanager.posit.co", current_repos, fixed = TRUE))
if (!using_p3m && !is.null(os_codename)) {
    options(repos = c(
        CRAN = sprintf(
            "https://packagemanager.posit.co/cran/__linux__/%s/latest",
            os_codename
        )
    ))
    message("Using Posit Package Manager binaries for Ubuntu '", os_codename, "'.")
} else {
    message("Using existing repository configuration: ",
            paste(current_repos, collapse = ", "))
}

# ---- 1. Package list (edit when you add notebooks) ---------------------------
pkgs <- c(
    ## Knitting / authoring (several are already present in the base image)
    "rmarkdown", "knitr",
    ## Core data science
    "tidyverse", "viridis", "gridExtra",
    ## Kepler KPT notebook (V5): data download + fitting
    "httr", "jsonlite", "CircStats", "FITSio", "reticulate",
    ## Other TCIU / Spacekime course notebooks: interactive + 3D graphics
    "plotly", "rgl", "manipulateWidget",
    ## R language support inside VS Code (IntelliSense + plot viewer)
    "languageserver", "httpgd"
)

# ---- 2. Install what is missing ----------------------------------------------
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0L) {
    message("Installing ", length(missing), " package(s): ",
            paste(missing, collapse = ", "))
    install.packages(
        missing,
        Ncpus = max(1L, parallel::detectCores() - 1L)
    )
} else {
    message("All required packages are already installed; nothing to do.")
}

# ---- 3. Report ----------------------------------------------------------------
ok <- pkgs %in% rownames(installed.packages())
versions <- vapply(pkgs, function(p) {
    if (p %in% rownames(installed.packages())) {
        as.character(utils::packageVersion(p))
    } else {
        "-"
    }
}, character(1))

report <- data.frame(
    package = pkgs,
    version = versions,
    status  = ifelse(ok, "OK", "MISSING"),
    row.names = NULL
)
cat("\n--- R package status -------------------------------------------\n")
print(report, right = FALSE)
cat("----------------------------------------------------------------\n")

if (all(ok)) {
    message("All required R packages are installed.")
} else {
    warning(
        "MISSING packages: ", paste(pkgs[!ok], collapse = ", "),
        "\nRetry manually with:\n  install.packages(c('",
        paste(pkgs[!ok], collapse = "','"), "'))"
    )
}

# Non-interactive runs (Rscript, prebuilds, CI) exit non-zero so failures are
# detectable; interactive runs (RStudio console) just print the report above.
if (!interactive()) {
    quit(status = if (all(ok)) 0L else 1L)
}
