# Whether both units of catchability end at the same optimum when hyperstability is fixed at 1: they are then
# one model, without a prior or bounds on q. From two starts, "own" (the source's values, q converted, the same
# point in both units) and "default" (B0 and q by opal_config()'s rules in each unit), and with
# opal_multistart() from the default start. opal: this branch merged locally with tmp-301-mcmc.
# Rscript 06-optima.R <model> [<number of jittered starts>]
source("common.R")
a <- commandArgs(TRUE)
model <- a[1]
n <- if (length(a) > 1L) as.integer(a[2]) else 0L
base <- study_config(model)
row <- function(cfg, name) cfg$parameters$parameter == name
free_q <- function(cfg) {
  q <- row(cfg, "catchability")
  cfg$parameters$prior[q] <- "none"
  cfg$parameters$prior_par1[q] <- cfg$parameters$prior_par2[q] <- NA_real_
  cfg$parameters$lower[q] <- 0
  cfg$parameters$upper[q] <- Inf
  cfg
}
default_start <- function(cfg) {
  cfg$parameters$origin[row(cfg, "B0")] <- "data"
  cfg <- quiet(ns$.opal_config_b0(cfg)$cfg)
  for (index in unique(cfg$data$indices$index)) {
    cfg <- quiet(form(cfg, "catchability", index, "estimated"))
  }
  cfg
}
unit <- function(cfg) quiet(setting(cfg, "catchability_unit", "uncentred"))
configs <- list(own = list(centred = base, uncentred = unit(base)),
                default = list(centred = default_start(base), uncentred = default_start(unit(base))))
control <- list(eval.max = 4000, iter.max = 4000)
result <- function(start, unit, x, objective, best = NA) {
  p <- x$fit$opt$par
  data.frame(model = model, start = start, unit = unit, objective = objective, B0 = exp(p[["log_B0"]]),
             gradient = max(abs(opal_rtmb(opal_build(x))$gr(p))), starts_at_best = best)
}
out <- NULL
for (start in names(configs)) for (u in names(configs[[start]])) {
  x <- quiet(opal_obj(quiet(opal_setup(free_q(configs[[start]][[u]]), engine = "event_walk"))))
  fit <- quiet(opal_fit(x, control = control, newton_steps = 5))
  out <- rbind(out, result(start, u, fit, fit$fit$opt$objective))
  if (n > 0L && start == "default") {
    m <- quiet(opal_multistart(opal_build(x), opal_jitter(opal_build(x), n = n, seed = 1),
                               control = control, newton_steps = 5))
    out <- rbind(out, result(sprintf("multistart, %d", n + 1L), u, m$fit, min(m$minima$objective),
                             m$minima$n_starts[which.min(m$minima$objective)]))
  }
}
write.csv(out, sprintf("optima-%s.csv", model), row.names = FALSE)
print(out, digits = 10)
