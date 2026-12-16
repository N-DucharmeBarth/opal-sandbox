#!/usr/bin/env bash
# Check an R environment prefix: R, opal/RTMB/TMB versions, an opal quickstart
# fit, Quarto. Usage: check-r-env.sh [prefix]   (default /opt/renv46)
set -euo pipefail
PREFIX=${1:-/opt/renv46}
export PATH="$PREFIX/bin:$PATH" LANG=C.UTF-8 LC_ALL=C.UTF-8
cd /tmp   # avoid the repo's .Rprofile (renv)
R --version | head -1
Rscript --no-init-file -e '
suppressMessages({library(opal); library(r4ss); library(yaml); library(data.table)})
cat("opal", as.character(packageVersion("opal")), "| RTMB", as.character(packageVersion("RTMB")),
    "| TMB", as.character(packageVersion("TMB")), "| r4ss", as.character(packageVersion("r4ss")), "\n")
inputs <- opaka_quickstart_inputs()
a <- opal_obj(inputs$data, inputs$parameters, inputs$map, metadata = list(stock = "Opakapaka"))
a <- suppressWarnings(suppressMessages(opal_fit(a)))
ref <- suppressWarnings(opal_read(system.file("extdata", "opaka_quickstart_fit.rds", package = "opal")))
d <- abs(a$fit$opt$objective - ref$fit$opt$objective)
cat("quickstart fit: objective", a$fit$opt$objective, "| bundled fit", ref$fit$opt$objective, "| diff", d, "\n")
if (!is.finite(d) || d > 0.01) stop("quickstart fit differs from the bundled fit")'
QUARTO_SHARE_PATH="$PREFIX/share/quarto" QUARTO_DENO="$PREFIX/bin/deno" \
  QUARTO_ESBUILD="$PREFIX/bin/esbuild" QUARTO_DART_SASS="$PREFIX/bin/sass" \
  QUARTO_PANDOC="$PREFIX/bin/pandoc" QUARTO_TYPST="$PREFIX/bin/typst" quarto --version
