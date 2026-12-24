suppressMessages(devtools::load_all("op", quiet = TRUE, helpers = FALSE)); setwd("op/tests/testthat")
for (f in list.files(".", "^helper.*R$")) source(f)
for (model in "opakapaka") {
  e <- walk_both(walk_config(model))$e
  e$random <- intersect(c("rdev_y", "rec_dev", "rdev"), names(e$parameters)); cat(model, "random", e$random, length(unlist(e$parameters[e$random])), "\n")
  d <- suppressWarnings(suppressMessages(.opal_residual_data(e$composition_records, e$comp_obs)))
  keep <- d$records$distribution == "multinomial"; cat("records", table(d$records$distribution), "residuals", sum(d$table$drawn), "\n")
  e$composition_records <- d$records; e$comp_obs <- d$comp_obs
  t <- system.time(o <- .opal_engine_object(e, .opal_engine_objective, e$parameters, silent = TRUE))[3]
  t1 <- system.time(v <- o$fn())[3]; t2 <- system.time(for (i in 1:5) o$fn(o$par * (1 + 1e-9 * i)))[3] / 5
  cat("build", t, "first Laplace", t1, "warm Laplace", t2, "value", v, "\n")
  e$parameters <- o$env$parList(par = o$env$last.par.best); s <- system.time({ o <- .opal_engine_object(e, .opal_engine_objective, e$parameters, silent = TRUE); o$fn() })[3]
  cat("rebuilt at the inner optimum: build and first Laplace", s, "\n")
  cells <- d$table$cell[d$table$drawn]; cells <- cells[round(quantile(seq_along(cells), c(0.52, 0.6)))]
  for (k in cells) { rec <- which(d$records$obs_start <= k & d$records$obs_end >= k); n <- d$records$n[rec]; ob <- d$comp_obs[k]; left <- sum(d$comp_obs[k:d$records$obs_end[rec]])
    one <- function(lab, ...) { s <- system.time(r <- RTMB::oneStepPredict(o, observation.name = "comp_obs", method = "oneStepGeneric", discrete = TRUE, subset = k, conditional = seq_len(k - 1L), seed = 1L, trace = FALSE, ...))[3]
      cat("cell", k, "observed", ob, "of", left, lab, "|", round(s, 1), "s | Fx", format(r$Fx, digits = 8), "px", format(r$px, digits = 6), "\n"); r }
    a <- one("walk, ytol 25", range = c(0, max(d$records$n) + 1), adaptive = FALSE, ytol = 25, maxit = max(d$records$n) + 1)
    sup <- 0:min(left, ob + 40); b <- one(paste("support of", length(sup)), discreteSupport = as.integer(sup)); e <- one("ends only", discreteSupport = as.integer(unique(c(0, ob, max(sup))))) }
}
