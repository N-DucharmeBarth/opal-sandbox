#!/usr/bin/env bash
# R 4.6.2 + opal 0.2.0 (02a0ad2) + r4ss + Quarto for the opal-sandbox case studies.
# For containers where CRAN and package-manager hosts are blocked but
# conda-forge and `git clone` from GitHub work. Installs into /opt/renv46;
# about 30 min on 4 cores (31 min in a clean run), almost all of it compiling
# R packages.
#
# conda-forge provides R itself, the compilers, the system libraries and
# Quarto (its R packages are not built for R 4.6). The R packages are built
# from source by install-from-mirrors.R: every package in opal's renv.lock at
# its locked version (the same set as opal's CI), from github.com/cran (one
# tag per CRAN release) or the locked GitHub commit, then the packages the
# sandbox scripts need on top.
set -euo pipefail

PREFIX=${PREFIX:-/opt/renv46}
WORK=${WORK:-$HOME/r-setup}
# opal 0.2.0 (tag v0.2.0); keep in step with renv.lock and tests.yaml
OPAL_REF=${OPAL_REF:-02a0ad2ffcbdee4dafcd811474ed40319cb2b430}
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
mkdir -p "$WORK/src" && cd "$WORK"

# 1. micromamba (static binary from conda-forge)
if [ ! -x mm/bin/micromamba ]; then
  curl -fsSL -o mm.tar.bz2 https://conda.anaconda.org/conda-forge/linux-64/micromamba-2.3.3-0.tar.bz2
  mkdir -p mm && tar -xjf mm.tar.bz2 -C mm
fi
export MAMBA_ROOT_PREFIX="$WORK/mamba"

# 2. R, compilers, system libraries for the compiled packages, and Quarto
if [ ! -x "$PREFIX/bin/R" ]; then
  mm/bin/micromamba create -y -p "$PREFIX" -c conda-forge \
    "r-base=4.6.2" gxx_linux-64 gcc_linux-64 gfortran_linux-64 make cmake pkg-config \
    libcurl openssl libxml2 libxml2-devel zlib icu freetype harfbuzz fribidi fontconfig \
    expat libpng libjpeg-turbo libtiff libwebp libuv libgit2 quarto
fi
export PATH="$PREFIX/bin:$PATH"
export MAKEFLAGS=-j4

# 3. opal at OPAL_REF; its renv.lock lists the package versions to install
cd "$WORK/src"
[ -d opal ] || git clone -q https://github.com/N-DucharmeBarth-NOAA/opal
git -C opal fetch -q origin "$OPAL_REF"
git -C opal checkout -q --detach FETCH_HEAD   # never a stale clone from an earlier run

# 4. R packages from source: opal's lock, then what the sandbox needs on top
#    (r4ss and the packages the case-study scripts and vignettes load)
cd /tmp   # avoid any project .Rprofile (renv)
WORK_SRC="$WORK/src/pkgs" Rscript --no-init-file "$HERE/install-from-mirrors.R" \
  "$WORK/src/opal/renv.lock" \
  github:r4ss/r4ss this.path data.table yaml testthat knitr rmarkdown patchwork \
  kableExtra forecast ggridges reshape2 viridis ellipse microbenchmark mvtnorm \
  posterior sparseinv loo circular sn statmod rapidjsonr slam clue skmeans movMF \
  rstan furrr future gh remotes coda corpcor

R CMD INSTALL "$WORK/src/opal"

# 5. Check
Rscript --no-init-file -e 'suppressMessages({library(opal); library(r4ss); library(yaml); library(data.table)});
  cat("R", as.character(getRversion()), "| opal", as.character(packageVersion("opal")),
      "| RTMB", as.character(packageVersion("RTMB")), "| TMB", as.character(packageVersion("TMB")),
      "| r4ss", as.character(packageVersion("r4ss")), "\n")'
QUARTO_SHARE_PATH="$PREFIX/share/quarto" quarto --version

cat <<MSG

Done. In each new shell:
  export PATH=$PREFIX/bin:\$PATH LANG=C.UTF-8 LC_ALL=C.UTF-8
  export QUARTO_SHARE_PATH=$PREFIX/share/quarto QUARTO_DENO=$PREFIX/bin/deno \\
         QUARTO_ESBUILD=$PREFIX/bin/esbuild QUARTO_DART_SASS=$PREFIX/bin/sass \\
         QUARTO_PANDOC=$PREFIX/bin/pandoc QUARTO_TYPST=$PREFIX/bin/typst
Run R scripts from outside the repo root (or with --no-init-file), because the
repo's .Rprofile activates renv, which tries to reach CRAN.
MSG
