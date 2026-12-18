#!/usr/bin/env bash
# =============================================================================
# APS-GDS / GPS-2027 tutorial (Spacekime/TCIU) -- Codespace provisioning script
#
# Runs ONCE automatically when the Codespace is first created (and inside the
# prebuild, if prebuilds are enabled). Safe to re-run manually at any time:
#     bash setup/post-create.sh
# Every step is idempotent and guarded: one failure does not block the others.
# =============================================================================

echo "============================================================"
echo " APS-GDS GPS-2027 tutorial: provisioning cloud environment"
echo " (first run may take 5-15 minutes; later runs are a no-op)"
echo "============================================================"

# ---- [1/4] OS-level runtime libraries for 3D (OpenGL) graphics --------------
echo
echo "[1/4] Installing OS runtime libraries (OpenGL, needed by rgl 3D plots) ..."
if command -v sudo >/dev/null 2>&1 && command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -qq \
        && sudo apt-get install -y -qq libgl1 libglu1-mesa libx11-6 xvfb \
        || echo "WARN: OS GL/X11 libraries were not installed; ggplot/plotly still work, only rgl 3D may fail."
else
    echo "SKIP: sudo / apt-get not available in this environment."
fi

# ---- [2/4] R packages --------------------------------------------------------
echo
echo "[2/4] Installing R packages (Posit binary builds where available) ..."
Rscript setup/install-packages.R \
    || echo "WARN: some R packages may be missing; inspect the report table above."

# ---- [3/4] Python 'lightkurve' (fast path for the Kepler notebook) ----------
echo
echo "[3/4] Installing Python package 'lightkurve' (optional acceleration) ..."
if command -v python3 >/dev/null 2>&1; then
    python3 -m pip install --quiet lightkurve \
        || python3 -m pip install --quiet --break-system-packages lightkurve \
        || echo "WARN: 'lightkurve' not installed; the Kepler notebook will use its pure-R MAST fallback method."
else
    echo "WARN: python3 not found; the Kepler notebook will use its pure-R MAST fallback method."
fi

# ---- [4/4] Smoke test --------------------------------------------------------
echo
echo "[4/4] Running environment smoke test ..."
Rscript setup/test-environment.R \
    || echo "WARN: see the table above; report anything marked FAIL to a session helper."

echo
echo "==================== PROVISIONING COMPLETE ===================="
echo " * RStudio Server : opens in a browser tab automatically (port 8787);"
echo "                   reopen any time via the PORTS tab -> 'RStudio Server'."
echo " * Copilot        : click the Copilot icon in the VS Code toolbar and"
echo "                   sign in with GitHub."
echo " * Start here     : notebooks/00_Environment_Test.Rmd"
echo " * Main tutorial  : notebooks/Kepler_KPT_Implementation_V5.Rmd"
echo "==============================================================="
