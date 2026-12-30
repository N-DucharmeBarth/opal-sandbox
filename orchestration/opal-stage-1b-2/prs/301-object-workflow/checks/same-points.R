# Where the two fits of first-fits.R end apart: both engines at both end points.
# Rscript --no-init-file same-points.R <library> <opal checkout> <model> <rds of first-fits.R>
a <- commandArgs(TRUE); library(opal, lib.loc = a[1]); suppressMessages(library(testthat))
env <- new.env(parent = asNamespace("opal"))
for (f in list.files(file.path(a[2], "tests/testthat"), "^helper-", full.names = TRUE)) sys.source(f, env)
quiet <- function(x) suppressWarnings(suppressMessages(x))
s <- quiet(opal_setup(env$walk_config(a[3]))); e <- quiet(opal:::.opal_engine_inputs(s$config))
new <- opal:::.opal_engine_object(e, opal:::.opal_engine_objective, silent = TRUE)
old <- quiet(opal_rtmb(opal_build(opal_obj(s)), fresh = TRUE))
r <- readRDS(a[4])
# The two engines may hold the parameters in another order (wcpo_bet: log_cpue_q): by element.
key <- function(p) paste(names(p), ave(seq_along(p), names(p), FUN = seq_along))
to_new <- match(key(new$par), key(old$par)); to_old <- match(key(old$par), key(new$par))
for (n in names(r)) {
  given <- unname(r[[n]]$opt$par)
  p <- if (n == "new") given else given[to_new]; q <- if (n == "old") given else given[to_old]
  g <- as.vector(new$gr(p)); h <- as.vector(old$gr(q))[to_new]
  cat(sprintf("%s's end point: %.12g / %.12g (relative %.1g); gradients differ by %.1g of the largest, %.3g; %s\n", n,
    new$fn(p), old$fn(q), abs(new$fn(p) / old$fn(q) - 1), max(abs(g - h)) / max(abs(h)), max(abs(h)), r[[n]]$opt$message))
}
