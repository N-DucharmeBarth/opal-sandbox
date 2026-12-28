# What the study's zero-cell patch saved for the multinomial, and what the
# constant does to the Dirichlet-multinomial counts (review of #296, B2).
# Needs opal b69f483b + the study's dm-zero-cell.patch.
# Usage: OPAL_ZC=<that checkout> Rscript --no-init-file zero-cells.R
Sys.setenv(OMP_NUM_THREADS = 1, OPENBLAS_NUM_THREADS = 1)
suppressMessages(pkgload::load_all(Sys.getenv("OPAL_ZC"), quiet = TRUE))
e <- new.env(); for (x in list.files(file.path(Sys.getenv("OPAL_ZC"), "data"), full.names = TRUE)) load(x, e)
q <- opaka_quickstart_inputs()
models <- list(opakapaka = list(q$data, q$parameters, q$map), io_yft = list(e$io_yft_data, e$io_yft_parameters, e$io_yft_map),
               opal_baseline = list(e$opal_baseline_data, e$opal_baseline_parameters, e$opal_baseline_map))
tape_lines <- function(o) { f <- tempfile(); sink(f); RTMB::GetTape(o)$print(); sink(); length(readLines(f)) - 1L }
build <- function(d, m, skip) { options(opal.skip_zero_cells = skip); RTMB::MakeADFun(cmb(opal_model, d), m[[2]], map = m[[3]], silent = TRUE) }
# n and cell count of each sample, in the order of *_obs_flat
layout <- function(d, p) {
  g <- function(x) d[[paste0(p, "_", x)]]
  n <- unlist(g("n_fi")); nb <- g("nbins_i")
  if (is.null(nb)) { f <- rep(g("fishery_f"), lengths(g("n_fi"))); nb <- (g("maxbin") - g("minbin") + 1)[f] }
  i <- rep(seq_along(n), nb); stopifnot(length(i) == length(g("obs_flat"))); list(n = n, i = i)
}
# The multinomial data without the constant: the constant subtracted again, rescaled to n.
clean <- function(d, p) {
  k <- paste0(p, "_obs_flat"); x <- d[[k]]; if (is.null(x)) return(d)
  l <- layout(d, p); a <- d[[paste0(p, "_addtocomp")]]; stopifnot(length(a) == 1)
  # undo p = (raw + a) / (1 + n_bin * a); what is left at rounding level is 0
  x <- x / l$n[l$i] * (1 + tabulate(l$i)[l$i] * a) - a; x[x < 1e-12] <- 0
  d[[k]] <- x / rowsum(x, l$i)[l$i] * l$n[l$i]; d
}
for (nm in names(models)) {
  m <- models[[nm]]; d <- m[[1]]; d0 <- clean(clean(d, "lf"), "wf")
  z <- function(d) sum(d$lf_obs_flat == 0) + sum(d$wf_obs_flat == 0)
  cat(nm, "| cells", length(d$lf_obs_flat) + length(d$wf_obs_flat), "| zero in 0.2.0's data", z(d), "| zero without the constant", z(d0), "\n")
  a <- tape_lines(build(d, m, FALSE)); b <- tape_lines(build(d, m, TRUE)); g <- tape_lines(build(d0, m, TRUE))
  cat(sprintf("  tape lines: 0.2.0 %d; patch on 0.2.0's data %d (%.1f%%); patch without the constant %d (%.1f%%)\n", a, b, 100 * (b / a - 1), g, 100 * (g / a - 1)))
}
cat("\nDirichlet-multinomial integer counts with and without the constant\n")
for (nm in names(models)) for (p in c("lf", "wf")) {
  d <- models[[nm]][[1]]; k <- paste0(p, "_obs_flat"); x <- d[[k]]; if (is.null(x)) next
  l <- layout(d, p); x0 <- clean(d, p)[[k]]
  # the same n for both, so that only the constant differs
  int <- function(v) unlist(Map(function(z, n) .opal_integerize_composition(z, n)$counts, split(v, l$i), l$n), use.names = FALSE)
  u <- int(x); w <- int(x0)
  cat(nm, p, "| samples", length(l$n), "cells", length(x), "| cells that differ", sum(u != w), "in", length(unique(l$i[u != w])),
      "samples, by at most", max(abs(u - w)), "| counts above 0 where the data are 0:", sum(u > 0 & x0 == 0), "| zero counts", sum(u == 0), "\n")
}

# Where the counts differ: are the cells ties in the largest-remainder step?
d <- models$io_yft[[1]]; x <- d$lf_obs_flat; l <- layout(d, "lf"); x0 <- clean(d, "lf")$lf_obs_flat; a <- d$lf_addtocomp
back <- (x0 / l$n[l$i] + a) / (1 + tabulate(l$i)[l$i] * a) * l$n[l$i]     # the constant added again
k <- function(v, i) .opal_integerize_composition(v[l$i == i], l$n[i])$counts
bad <- Filter(function(i) any(k(x, i) != k(x0, i)), seq_along(l$n))
gap <- vapply(bad, function(i) { j <- k(x, i) != k(x0, i); f <- (x0[l$i == i] / l$n[i] * floor(l$n[i] + 0.5))[j] %% 1; diff(range(f)) }, 0)
cat("io_yft samples that differ:", length(bad), "| largest spread of the remainders of their differing cells", signif(max(gap), 2),
    "| of these, samples that also differ after the constant is subtracted and added again:", sum(vapply(bad, function(i) any(k(x, i) != k(back, i)), TRUE)), "\n")
