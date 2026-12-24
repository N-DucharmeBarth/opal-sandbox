# Do project_dynamics() and get_cor_pairs() use uncertainty that is not valid with a
# parameter held at a bound, or a Hessian that is not positive definite? (#388)
# Report only. opal dev 59bd47ab installed; Rscript --no-init-file projections-check.R
# Run with OPAL_LIB set to a library holding opal dev 59bd47ab.
if (nzchar(Sys.getenv("OPAL_LIB"))) .libPaths(c(Sys.getenv("OPAL_LIB"), .libPaths()))
suppressMessages(library(opal))
stopifnot(packageVersion("opal") >= "0.2.3")
inp <- opaka_quickstart_inputs()
build <- function(par = inp$parameters, map = inp$map)
  suppressWarnings(RTMB::MakeADFun(cmb(opal_model, inp$data), par, map = map, silent = TRUE))
fit <- function(obj, lower, upper, start = obj$par) {
  opt <- list(par = pmin(pmax(start, lower), upper))
  for (i in 1:3) opt <- suppressWarnings(nlminb(opt$par, obj$fn, obj$gr, lower = lower,
    upper = upper, control = list(eval.max = 1e4, iter.max = 1e4)))
  obj$fn(opt$par); opt
}
base <- build(); b <- get_bounds(base, inp$parameters)
# The default start ends in a local minimum (objective 1832.41); a steeper first
# logistic slope (par_sel[1, 2]) gives a lower one (1831.67), used here.
start <- base$par; start[5] <- -2.76
free <- fit(base, b$lower, b$upper, start)
cat(sprintf("free fit: objective %.4f, max|gr| %.1e\n", free$objective, max(abs(base$gr(free$par)))))
base$fn(free$par)
se <- sqrt(diag(solve(base$he(free$par)))); base$fn(free$par)
# Held: position in obj$par; where it sits in the parameter list and the map.
held <- list(log_B0 = list(i = 1L, name = "log_B0", k = 1L),
             sel_slope = list(i = 5L, name = "par_sel", k = 4L),     # fleet 1 logistic slope, [1, 2]
             log_cpue_q2 = list(i = 3L, name = "log_cpue_q", k = 2L))
held$all_three <- NULL
cases <- c(lapply(held, list), list(all_three = unname(held)))

# The same model with the held parameters fixed at `value`.
fixed_model <- function(hs, value) {
  par <- inp$parameters; map <- inp$map
  for (j in seq_along(hs)) {
    h <- hs[[j]]; par[[h$name]][h$k] <- value[j]
    m <- map[[h$name]] %||% factor(seq_along(par[[h$name]]))
    lv <- as.integer(as.character(m)); lv[h$k] <- NA
    map[[h$name]] <- factor(lv)
  }
  build(par, map)
}

# Projections: the same future inputs for every model (no future recruitment
# noise, so the spread is the parameters' alone).
n_proj <- 5L; n_iter <- 2000L; d <- inp$data
rep0 <- base$report(free$par)
sel <- array(0, c(n_iter, d$n_fishery, n_proj, d$n_age))
for (y in seq_len(n_proj)) for (f in seq_len(d$n_fishery))
  sel[, f, y, ] <- rep(rep0$sel_fya[f, d$n_year, ], each = n_iter)
catch <- array(rep(d$catch_obs_ysf[d$n_year, , ], each = n_proj), c(n_proj, d$n_season, d$n_fishery))
rdev <- matrix(0, n_iter, n_proj)
project <- function(obj, seed) {
  draws <- matrix(NA_real_, n_iter, length(obj$par)); i <- 0L
  o <- obj
  o$report <- function(par) if (missing(par)) obj$report() else {
    i <<- i + 1L; draws[i, ] <<- par; obj$report(par) }
  set.seed(seed)
  out <- tryCatch(suppressWarnings({ capture.output(p <- project_dynamics(
    d, o, n_proj = n_proj, n_iter = n_iter, rdev_y = rdev, sel_fya = sel, catch_ysf = catch)); p }),
    error = function(e) e)
  if (inherits(out, "error")) return(out)
  list(sb = t(vapply(out, function(z) z$spawning_biomass_y[-1L], numeric(n_proj))), draws = draws)
}
stat <- function(p) {
  q <- apply(p$sb[, c(1, 3, 5)], 2, function(v) c(median = median(v), lo = unname(quantile(v, 0.05)),
                                                  hi = unname(quantile(v, 0.95)), sd = sd(v)))
  q
}
pairs_of <- function(obj, threshold) {
  x <- tryCatch(withCallingHandlers(get_cor_pairs(obj, threshold = threshold),
         warning = function(w) { message("  warning: ", conditionMessage(w)); invokeRestart("muffleWarning") }),
       error = function(e) paste("error:", conditionMessage(e)))
  if (is.data.frame(x)) paste(sprintf("%s~%s %.2f", x$par1, x$par2, x$correlation), collapse = "; ") else x
}
report <- function(label, a, b, k = NULL) {
  sa <- stat(a); sb <- stat(b)
  for (j in 1:3) cat(sprintf(
    "| %s | %d | %.0f / %.0f (%+.1f%%) | %.0f / %.0f | %.2f | %.0f-%.0f / %.0f-%.0f |\n",
    label, c(1, 3, 5)[j], sa["median", j], sb["median", j], 100 * (sa["median", j] / sb["median", j] - 1),
    sa["sd", j], sb["sd", j], sa["sd", j] / sb["sd", j], sa["lo", j], sa["hi", j], sb["lo", j], sb["hi", j]))
}

cat("\n== held at a bound: A = fit with the bound, B = refitted with the parameter fixed there\n")
cat("| case | year | median A / B | sd A / B | sd ratio | 90% A / B |\n|---|---|---|---|---|---|\n")
for (nm in names(cases)) {
  hs <- cases[[nm]]; if (!is.null(hs[[1]]) && is.null(hs[[1]]$i)) hs <- hs[[1]]
  i <- vapply(hs, `[[`, 1L, "i")
  lower <- b$lower; upper <- b$upper
  upper[i] <- free$par[i] - se[i]                      # a binding bound, one SE below
  A <- build(); oa <- fit(A, lower, upper, free$par)
  B <- fixed_model(hs, upper[i]); ob <- fit(B, lower[-i], upper[-i], oa$par[-i])
  pa <- project(A, 1L); pb <- project(B, 1L)
  cat(sprintf("<!-- %s: objective A %.4f B %.4f; max |A - B| of the others %.1e; gradient at held %s; convergence %d %d; PD A %s B %s -->\n",
      nm, oa$objective, ob$objective, max(abs(oa$par[-i] - ob$par)),
      paste(signif(A$gr(oa$par)[i], 3), collapse = ", "), oa$convergence, ob$convergence,
      all(eigen(A$he(oa$par))$values > 0), all(eigen(B$he(ob$par))$values > 0)))
  A$fn(oa$par); B$fn(ob$par)
  report(nm, pa, pb)
  beyond <- vapply(i, function(j) mean(pa$draws[, j] > upper[j] + 1e-12), 0)
  cat(sprintf("<!-- %s: share of draws beyond the bound: %s -->\n", nm, paste(sprintf("%.2f", beyond), collapse = ", ")))
  A$fn(oa$par); B$fn(ob$par)
  for (th in c(0.9, 0.5)) cat(sprintf("<!-- %s cor > %.1f\n  A: %s\n  B: %s -->\n", nm, th, pairs_of(A, th), pairs_of(B, th)))
}

cat("\n== control: the well-behaved fit (A) against the same parameters fixed at their estimates (B)\n")
base$fn(free$par)
a <- project(base, 1L); a2 <- project(base, 2L)
cat("| case | year | median A / B | sd A / B | sd ratio | 90% A / B |\n|---|---|---|---|---|---|\n")
report("noise: seed 1 vs 2", a, a2)
for (nm in names(cases)) {
  hs <- cases[[nm]]; if (!is.null(hs[[1]]) && is.null(hs[[1]]$i)) hs <- hs[[1]]
  i <- vapply(hs, `[[`, 1L, "i")
  B <- fixed_model(hs, free$par[i]); ob <- fit(B, b$lower[-i], b$upper[-i], free$par[-i])
  report(nm, a, project(B, 1L))
  B$fn(ob$par); for (th in c(0.9, 0.5)) cat(sprintf("<!-- control %s cor > %.1f fixed: %s -->\n", nm, th, pairs_of(B, th)))
}
base$fn(free$par); for (th in c(0.9, 0.5)) cat(sprintf("<!-- control free cor > %.1f: %s -->\n", th, pairs_of(base, th)))
