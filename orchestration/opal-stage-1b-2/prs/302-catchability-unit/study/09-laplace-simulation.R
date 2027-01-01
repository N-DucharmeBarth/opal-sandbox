# Which unit does better with random recruitment deviations? Data of the small model of helper-spec-301.R
# with 25 years, one index (q 0.002) of every year with an SD of `sd`, simulated from a known stock with new
# deviations each time, and fitted by Laplace in both units, without a prior or bounds on q. B0 and q estimated. "integrated": q
# integrated too, with a flat prior on log q, which is the same in both units (10-joint.R).
# A fit whose B0 runs off (more than 20 times the truth) in either unit has no estimate; it is counted apart.
# Rscript 09-laplace-simulation.R <first> <last> <sd> [<index years from> <catch level> <sigma_R>]
source("common.R")
h <- helpers
a <- as.numeric(commandArgs(TRUE))
years <- 25L
level <- if (length(a) > 4L) a[5] else 1.3
catch <- level * c(20, 30, 40, 50, 60, 70, 80, 80, 80, 70, 60, 60, 50, 50, 40, 40, 40, 30, 30, 30, 30, 30, 30, 30, 30)
from <- if (length(a) > 3L) a[4] else 1
index <- seq(from, years)
cfg <- h$s301_config(catch = catch, value = rep(1, length(index)), sd = rep(a[3], length(index)),
                     index_years = index, rec_lambda = 1,
                     estimate = c("B0", "catchability", "recruitment_deviation"))
p <- cfg$parameters
q <- p$parameter == "catchability"
p$lower[q] <- 0
p$upper[q] <- Inf
p$random[p$parameter == "recruitment_deviation"] <- TRUE
# No limit on a deviation.
cfg$parameters <- p
inputs <- quiet(opal_setup(cfg, engine = "event_walk"))$engine_inputs
inputs$parameters$log_cpue_q <- log(0.002)
true_B0 <- 660 * 2
inputs$parameters$log_B0 <- log(true_B0)
sigma_r <- if (length(a) > 5L) a[6] else 0.4
inputs$parameters$log_sigma_r <- log(sigma_r)
inputs$options$catchability_unit <- "uncentred"
objective <- ns$.opal_engine_objective
simulator <- ns$.opal_engine_object(inputs, objective, silent = TRUE)
fit <- function(unit, obs) {
  i <- inputs
  i$options$catchability_unit <- if (unit == "integrated") "uncentred" else unit
  if (unit == "integrated") i$random <- c(i$random, "log_cpue_q")
  i$index_obs[] <- obs
  centre <- ns$.opal_catchability_centres(i$parameters, i)$centre
  if (unit == "centred") i$parameters$log_cpue_q <- i$parameters$log_cpue_q + centre
  r <- ns$.opal_engine_object(i, objective, silent = TRUE)
  opt <- tryCatch(stats::nlminb(r$par, r$fn, r$gr, control = list(iter.max = 500, eval.max = 500)),
                  error = function(e) NULL)
  if (is.null(opt)) return(NULL)
  sd <- tryCatch(RTMB::sdreport(r), error = function(e) NULL)
  at <- r$env$parList(opt$par)
  walk <- ns$.opal_engine(at, i)
  data.frame(unit = unit, B0 = exp(opt$par[["log_B0"]]),
             se = if (is.null(sd) || !sd$pdHess) NA else sqrt(sd$cov.fixed["log_B0", "log_B0"]),
             objective = opt$objective, gradient = max(abs(r$gr(opt$par))),
             last = utils::tail(walk$spawning_output, 1L))
}
out <- NULL
for (s in seq(a[1], a[2])) {
  set.seed(s)
  x <- simulator$simulate()
  at <- inputs$parameters
  at$rdev_est <- x$rdev_est
  walk <- ns$.opal_engine(at, inputs)
  # A stock that the catches have taken is no data set.
  if (walk$penalty > 1e-6) next
  both <- rbind(fit("centred", x$index_obs), fit("uncentred", x$index_obs))
  both <- rbind(both, fit("integrated", x$index_obs))
  if (nrow(both) < 3L) next
  out <- rbind(out, cbind(set = s, both, true_B0 = true_B0, true_last = utils::tail(walk$spawning_output, 1L)))
}
write.csv(out, sprintf("results/simulation-sd%g-from%g-catch%g-sigma%g-%g-%g.csv", a[3], from, level,
                       sigma_r, a[1], a[2]), row.names = FALSE)
summary_of <- function(d) {
  e <- log(d$B0 / d$true_B0)
  l <- log(d$last / d$true_last)
  data.frame(sets = nrow(d), bias_B0 = mean(e), median_B0 = stats::median(e), rmse_B0 = sqrt(mean(e^2)),
             covered = mean(abs(e) < 1.96 * d$se, na.rm = TRUE), no_se = sum(is.na(d$se)),
             bias_last = mean(l), median_last = stats::median(l), rmse_last = sqrt(mean(l^2)),
             gradient = max(d$gradient))
}
# No estimate: B0 runs off or the optimiser has not arrived, for any of the three.
bad <- out$B0 > 20 * out$true_B0 | out$gradient > 0.01 | is.na(out$se)
off <- unique(out$set[bad])
cat("sets", length(unique(out$set)), "; left out", length(off), ":\n")
print(tapply(bad, out$unit, sum))
kept <- out[!out$set %in% off, ]
print(do.call(rbind, by(kept, kept$unit, summary_of)), digits = 3)
# Paired: the change of the absolute error of log B0 and log of the last spawning output from "centred".
for (u in c("uncentred", "integrated")) for (what in c("B0", "last")) {
  error <- function(unit) {
    d <- kept[kept$unit == unit, ]
    abs(log(d[[what]] / d[[paste0("true_", what)]]))
  }
  d <- error(u) - error("centred")
  cat(u, "against centred, absolute error of log", what, ": mean", signif(mean(d), 2), "SE",
      signif(stats::sd(d) / sqrt(length(d)), 2), "; larger in", sum(d > 0), "of", length(d), "\n")
}
