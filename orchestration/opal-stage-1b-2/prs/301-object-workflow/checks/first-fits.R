# First fits on the new engine, before #301: the same nlminb() on both engines, from the same
# starts, for a bundled model under the legacy preset (and, where asked, the default one).
# Rscript --no-init-file first-fits.R <library with opal> <opal checkout> <model> <out.rds>
a <- commandArgs(TRUE)
library(opal, lib.loc = a[1])
suppressMessages(library(testthat))
env <- new.env(parent = asNamespace("opal"))
for (f in basename(list.files(file.path(a[2], "tests/testthat"), "^helper-"))) sys.source(
  file.path(a[2], "tests/testthat", f), env)
quiet <- function(x) suppressWarnings(suppressMessages(x))
both <- quiet(evalq(walk_both(walk_config(MODEL)), list2env(list(MODEL = a[3]), parent = env)))
e <- both$e
setup <- quiet(opal::opal_setup(env$walk_config(a[3])))
time <- function(x) unname(system.time(x)[["elapsed"]])
t_new <- time(new <- opal:::.opal_engine_object(e, opal:::.opal_engine_objective, silent = TRUE))
x <- quiet(opal_build(opal_obj(setup)))
t_old <- time(old <- opal_rtmb(x, fresh = TRUE))
b <- x$bounds
# Bounds of the new vector: by parameter and position, the first element of each map level.
place <- do.call(rbind, lapply(names(e$parameters), function(n) {
  m <- e$map[[n]]
  lev <- if (is.null(m)) seq_along(e$parameters[[n]]) else as.integer(m)
  k <- which(!is.na(lev) & !duplicated(lev)); k <- k[order(lev[k])]
  if (length(k)) data.frame(parameter = n, position = k)
}))
stopifnot(identical(place$parameter, names(new$par)))
i <- match(paste(place$parameter, place$position), paste(e$bounds$parameter, e$bounds$position))
lo <- e$bounds$lower[i]; hi <- e$bounds$upper[i]
fit <- function(o, lo, hi) {
  par <- o$par; t <- time(for (k in 1:2) {
    r <- nlminb(par, o$fn, o$gr, lower = lo, upper = hi, control = list(eval.max = 10000, iter.max = 10000)); par <- r$par })
  g <- as.vector(o$gr(r$par)); g[r$par <= lo + 1e-8 | r$par >= hi - 1e-8] <- 0
  list(opt = r, time = t, gradient = max(abs(g)))
}
f_new <- fit(new, lo, hi); f_old <- fit(old, b$lower, b$upper)
cat(sprintf("%s: parameters %d / %d; start %.10g / %.10g; end %.10g / %.10g; gradient %.2g / %.2g; iterations %d / %d; fit %.1f / %.1f s; build %.1f / %.1f s\n",
  a[3], length(new$par), length(old$par), new$fn(new$par), old$fn(old$par), f_new$opt$objective,
  f_old$opt$objective, f_new$gradient, f_old$gradient, f_new$opt$iterations, f_old$opt$iterations,
  f_new$time, f_old$time, t_new, t_old))
wn <- opal:::.opal_engine(new$env$parList(f_new$opt$par), e, keep_history = TRUE)
ro <- old$report(f_old$opt$par)
rel <- function(p, q) max(abs(p - q) / pmax(abs(q), 1e-300))
cat(sprintf("  largest relative difference: spawning output %.2g, unfished %.2g; B0 %.6g / %.6g; penalty %.3g / %.3g\n",
  rel(wn$spawning_output, ro$spawning_biomass_y), rel(wn$spawning_output_unfished, ro$spawning_biomass0_y),
  exp(new$env$parList(f_new$opt$par)$log_B0), exp(old$env$parList(f_old$opt$par)$log_B0), wn$penalty, ro$lp_penalty))
saveRDS(list(new = f_new, old = f_old), a[4])
