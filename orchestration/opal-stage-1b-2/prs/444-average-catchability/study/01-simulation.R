# Does averaging over catchability do as well as the centred unit? Data of the small model of helper-spec-301.R
# with 25 years, simulated from a known stock (B0 1320, sigma_R 0.3, q 0.002, an SD of the index of 0.1) with new
# deviations each time, each fitted with opal_fit() in four forms: "centred" and "uncentred", both without
# averaging, and the two units with averaging. No prior; B0, catchability and the random deviations estimated.
# Scenarios: "all" an index of every year; "last15" of the last 15 years; "two" one index of years 1 to 12 and one
# of 13 to 25, each with its own q; "sigma" as "all" with sigma_R estimated.
# Rscript 01-simulation.R <scenario> <first> <last>
source("common.R")
h <- helpers
a <- commandArgs(TRUE)
scenario <- a[1]
sets <- seq(as.integer(a[2]), as.integer(a[3]))
catch <- 1.6 * c(20, 30, 40, 50, 60, 70, 80, 80, 80, 70, 60, 60, 50, 50, 40, 40, 40, rep(30, 8))
index <- if (scenario == "last15") 11:25 else 1:25
free <- c("B0", "catchability", "recruitment_deviation")
cfg <- h$s301_config(catch = catch, value = rep(1, length(index)), sd = rep(0.1, length(index)),
                     index_years = index, rec_lambda = 1, estimate = free)
if (scenario == "two") {
  # A second index: its rows in every table that names the first.
  cfg$data$indices$index <- ifelse(cfg$data$indices$year <= 2012, "cpue", "late")
  for (table in c("parameters", "versions", "version_map", "likelihood", "timing")) {
    d <- cfg[[table]]
    of <- if (table == "versions") d$version %in% "cpue" else
      (d$target %in% "cpue" | if (is.null(d$version)) FALSE else d$version %in% "cpue")
    new <- d[of, , drop = FALSE]
    for (column in intersect(c("target", "version"), names(d))) {
      new[[column]][new[[column]] %in% "cpue"] <- "late"
    }
    if (table == "timing") {
      late <- of & d$year > 2012
      cfg$timing$target[late] <- "late"
    } else {
      cfg[[table]] <- rbind(d, new)
    }
  }
}
p <- cfg$parameters
q <- p$parameter == "catchability"
p$lower[q] <- 0
p$upper[q] <- Inf
p$init[q] <- 0.002
p$init[p$parameter == "B0"] <- 1320
p$random[p$parameter == "recruitment_deviation"] <- TRUE
p$init[p$parameter == "sigma_r"] <- 0.3
if (scenario == "sigma") {
  p$estimate[p$parameter == "sigma_r"] <- TRUE
  p$lower[p$parameter == "sigma_r"] <- 0.01
  p$upper[p$parameter == "sigma_r"] <- 3
}
cfg$parameters <- p
form_of <- function(unit, average) {
  out <- cfg
  out$settings <- ns$.opal_place_setting(out$settings, "catchability_unit", unit)
  out$settings <- ns$.opal_place_setting(out$settings, "average_catchability", average)
  # The same starts: the q of the simulated stock, in the unit.
  if (unit == "centred") out$parameters$init[q] <- 1
  out
}
forms <- list(centred = form_of("centred", "no"), uncentred = form_of("uncentred", "no"),
              averaged = form_of("uncentred", "auto"), `averaged, centred` = form_of("centred", "yes"))
object <- function(cfg) quiet(opal_build(opal_obj(opal_setup(cfg, engine = "event_walk"))))
simulated <- object(forms$uncentred)
simulator <- opal_rtmb(simulated)
inputs <- ns$.opal_object_inputs(simulated)
last <- function(x) utils::tail(x, 1L)
fit <- function(form, obs) {
  cfg <- forms[[form]]
  cfg$data$indices$value[inputs$index_records$row] <- exp(obs)
  x <- object(cfg)
  time <- system.time(x <- tryCatch(quiet(opal_fit(x, check = FALSE)), error = function(e) NULL))[["elapsed"]]
  none <- data.frame(form = form, B0 = NA, se = NA, sigma_r = NA, objective = NA, gradient = NA, last = NA,
                     time = time)
  if (is.null(x)) return(none)
  r <- opal_rtmb(x)
  sd <- tryCatch(RTMB::sdreport(r), error = function(e) NULL)
  par <- x$fit$opt$par
  walk <- ns$.opal_engine(x$fit$parameters, ns$.opal_object_inputs(x))
  data.frame(form = form, B0 = exp(par[["log_B0"]]),
             se = if (is.null(sd) || !sd$pdHess) NA else sqrt(sd$cov.fixed["log_B0", "log_B0"]),
             sigma_r = if (scenario == "sigma") exp(par[["log_sigma_r"]]) else NA,
             objective = x$fit$opt$objective, gradient = max(abs(r$gr(par))),
             last = last(walk$spawning_output), time = time)
}
out <- NULL
for (s in sets) {
  set.seed(s)
  x <- simulator$simulate()
  at <- inputs$parameters
  at$rdev_est <- x$rdev_est
  walk <- ns$.opal_engine(at, inputs)
  # A stock that the catches have taken is no data set.
  if (walk$penalty > 1e-6) next
  out <- rbind(out, cbind(set = s, do.call(rbind, lapply(names(forms), fit, x$index_obs)),
                          true_B0 = 1320, true_last = last(walk$spawning_output)))
}
write.csv(out, sprintf("results/%s-%d-%d.csv", scenario, min(sets), max(sets)), row.names = FALSE)
