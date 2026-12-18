#!/usr/bin/env Rscript
# =============================================================================
# APS-GDS / GPS-2027 tutorial (Spacekime/TCIU) -- environment smoke test.
#
# Usage:   Rscript setup/test-environment.R
#
# Prints a PASS/FAIL table. Exits non-zero if a CRITICAL check fails, so
# prebuilds and post-create logs surface problems early. Informational checks
# (Python / lightkurve) never change the exit status: the Kepler notebook has
# a built-in pure-R fallback for them.
#
# v1.1 (2026-12-19): crash fix. In R >= 4.5, data.frame() treats a NULL or
#   zero-length column as a 0-ROW argument, so a NULL `note` (which the old
#   check 3 produced exactly when ALL packages were installed!) aborted the
#   whole test with
#       Error in data.frame(...) : arguments imply differing number of rows: 1, 0
#   The `add()` helper now coerces every column to length 1, and check 3
#   never returns NULL. The crash was therefore a *symptom of success*:
#   it could only fire in a fully provisioned environment.
# =============================================================================

results <- list()
add <- function(check, critical, ok, note = "") {
    ## Defensive: a smoke-test helper must never crash the test itself.
    if (is.null(check) || length(check) == 0L) check <- "(missing)"
    check    <- as.character(check)[[1L]]
    critical <- isTRUE(critical)
    if (is.null(note) || length(note) == 0L) note <- ""
    note <- as.character(note)[[1L]]
    results[[length(results) + 1L]] <<- data.frame(
        check    = check,
        critical = critical,
        result   = ifelse(isTRUE(ok), "PASS", "FAIL"),
        note     = note,
        stringsAsFactors = FALSE
    )
    invisible(NULL)
}

cat("== APS-GDS GPS-2027 environment smoke test ==\n")
cat("R version:", R.version.string, "\n\n")

# ---- 1. R version -------------------------------------------------------------
add("R version >= 4.4", TRUE, getRversion() >= "4.4",
    as.character(getRversion()))

# ---- 2. CRAN repositories reachable -------------------------------------------
repos_ok <- tryCatch({
    r <- unlist(getOption("repos"))
    !any(r == "@CRAN@") && length(r) > 0L
}, error = function(e) FALSE)
add("CRAN repositories configured (P3M/CRAN)", TRUE, repos_ok,
    paste(unlist(getOption("repos")), collapse = ", "))

# ---- 3. All tutorial packages installed ---------------------------------------
need <- c("tidyverse", "viridis", "gridExtra", "httr", "jsonlite", "CircStats",
          "FITSio", "plotly", "rgl", "manipulateWidget", "rmarkdown", "knitr")
have <- need %in% rownames(installed.packages())
pkgs_note <- if (all(have)) {
    "all installed (setup/install-packages.R)"
} else {
    paste("missing:", paste(need[!have], collapse = ", "))
}
add(sprintf("all %d tutorial R packages installed", length(need)), TRUE,
    all(have), pkgs_note)

# ---- 4. tidyverse actually loads ----------------------------------------------
tv_ok <- tryCatch({
    suppressMessages(requireNamespace("tidyverse", quietly = TRUE))
}, error = function(e) FALSE)
add("tidyverse loads", TRUE, tv_ok, "")

# ---- 5. pandoc available (needed to knit HTML) ---------------------------------
pd <- tryCatch(rmarkdown::find_pandoc(), error = function(e) NULL)
pandoc_ok <- !is.null(pd) && length(pd$version) > 0L &&
    nzchar(as.character(pd$version))
add("pandoc available (knitting to HTML)", TRUE, pandoc_ok,
    if (pandoc_ok) as.character(pd$version) else "not found; rmarkdown::render() will fail")

# ---- 6. Base graphics device works (PNG) ---------------------------------------
png_ok <- FALSE; png_note <- ""
f <- tempfile(fileext = ".png")
tryCatch({
    grDevices::png(f, width = 200, height = 200, bg = "white")
    print(ggplot2::qplot(mtcars$wt, mtcars$mpg))
    grDevices::dev.off()
    png_ok <- file.exists(f) && file.size(f) > 0
}, error = function(e) png_note <<- conditionMessage(e))
unlink(f)
add("ggplot renders to a graphics file", TRUE, png_ok, png_note)

# ---- 7. plotly widget builds ----------------------------------------------------
pl_ok <- tryCatch({
    inherits(plotly::plot_ly(x = ~1:5, y = ~1:5), "htmlwidget")
}, error = function(e) FALSE)
add("plotly interactive widget builds", TRUE, pl_ok, "")

# ---- 8. rgl 3D engine (headless / WebGL) ---------------------------------------
rgl_ok <- FALSE; rgl_note <- ""
tryCatch({
    if (!requireNamespace("rgl", quietly = TRUE)) stop("rgl not installed")
    options(rgl.useNULL = TRUE)  # required in the cloud: no physical display
    rgl::open3d()
    rgl::spheres3d(x = rnorm(10), y = rnorm(10), z = rnorm(10), radius = 0.1)
    w <- rgl::rglwidget()
    rgl::close3d()
    rgl_ok <- inherits(w, "htmlwidget")
}, error = function(e) rgl_note <<- conditionMessage(e))
add("rgl 3D engine works headless (WebGL)", FALSE, rgl_ok, rgl_note)

# ---- 9. Python bridge for reticulate (informational) ---------------------------
py_ok <- tryCatch({
    requireNamespace("reticulate", quietly = TRUE) && reticulate::py_available()
}, error = function(e) FALSE)
add("Python available to reticulate (optional)", FALSE, py_ok,
    "informational; Kepler notebook falls back to pure-R MAST")

lk_ok <- tryCatch({
    requireNamespace("reticulate", quietly = TRUE) &&
        reticulate::py_module_available("lightkurve")
}, error = function(e) FALSE)
add("Python 'lightkurve' available (optional)", FALSE, lk_ok,
    "informational; Kepler notebook falls back to pure-R MAST")

# ---- 10. End-to-end micro-knit (Rmd -> HTML) ----------------------------------
knit_ok <- FALSE; knit_note <- ""
tmp_dir <- tempfile("knittest"); dir.create(tmp_dir, recursive = TRUE)
rmd <- file.path(tmp_dir, "t.Rmd")
writeLines(c(
    "---", "title: 'knit test'", "output: html_document", "---", "",
    "```{r}", "sum(1:5)", "```"
), rmd)
tryCatch({
    out <- rmarkdown::render(rmd, output_dir = tmp_dir, quiet = TRUE)
    knit_ok <- file.exists(out) && file.size(out) > 0
}, error = function(e) knit_note <<- conditionMessage(e))
unlink(tmp_dir, recursive = TRUE)
add("end-to-end knit: Rmd -> HTML", TRUE, knit_ok, knit_note)

# ---- Report --------------------------------------------------------------------
res <- do.call(rbind, results)
cat("\n==================== ENVIRONMENT SMOKE TEST ====================\n")
print(res, right = FALSE, row.names = FALSE)
cat("================================================================\n")

crit_fail <- sum(res$critical & res$result == "FAIL")
if (crit_fail == 0L) {
    cat("ALL CRITICAL CHECKS PASSED - the tutorial environment is ready.\n")
} else {
    cat(crit_fail, " CRITICAL CHECK(S) FAILED - see the table above.\n")
    cat("Try:  Rscript setup/install-packages.R   and re-run this test.\n")
    cat("If the problem persists, ask a session helper (ReadMe.md, Part C).\n")
}

if (!interactive()) {
    quit(status = if (crit_fail == 0L) 0L else 1L)
}
