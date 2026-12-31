# An estimated hyperstability omega under four forms of the prediction of an index (review S2, D1):
#   centred          log q + omega log V - centre                (0.2.0)
#   power            log q + omega log V                         ("uncentred" as in Stock Synthesis)
#   mean             log q + log Vm + omega log(V / Vm), Vm the mean of V over the rows of the index
#   unfished         the same with the unfished equilibrium V instead of Vm
# The last two are only here: the engine's function is replaced in this session. The small model of
# helper-spec-301.R, its stock times `scale`, an index of every year, default start, bounds and
# prior of q. Rscript 04-hyperstability.R
source("common.R")
h <- helpers
original <- ns$.opal_index_expected
reference <- function(form) function(vulnerable, parameters, inputs) {
  "[<-" <- RTMB::ADoverload("[<-")
  r <- inputs$index_records
  omega <- exp(parameters$log_cpue_omega[r$hyperstability])
  if (form == "mean") {
    v <- 0 * vulnerable
    for (i in unique(r$index)) v[r$index == i] <- mean(vulnerable[r$index == i])
  } else {
    # Of this model: 280 fish for a B0 of 660.
    v <- 280 / 660 * exp(parameters$log_B0)
  }
  list(mean = log(1 + parameters$cpue_creep[r$creep] * r$creep_step) + log(v) +
         omega * log(vulnerable / v) + parameters$log_cpue_q[1], sd = r$sd_log)
}
use <- function(form) {
  assignInNamespace(".opal_index_expected",
                    if (form %in% c("centred", "power")) original else reference(form), "opal")
}
catch <- c(80, 100, 90, 60, 20)
fit <- function(form, omega, scale, sd = 0.05, error = rep(0, 5), estimate = NULL) {
  use(form)
  V <- scale * h$s301_walk(catch = catch)$V
  value <- exp(omega * log(V / mean(V)) + error)
  cfg <- h$s301_config(catch = scale * catch, value = value, sd = rep(sd, 5))
  set <- function(parameter, column, x) {
    cfg$parameters[[column]][cfg$parameters$parameter == parameter] <<- x
  }
  set("B0", "init", 660 * scale)
  set("B0", "upper", 1e12)
  set("index_hyperstability", "estimate", TRUE)
  set("index_hyperstability", "lower", 0.05)
  set("index_hyperstability", "upper", 5)
  for (p in estimate) set(p, "estimate", TRUE)
  if (form != "centred") cfg <- quiet(setting(cfg, "catchability_unit", "uncentred"))
  cfg <- quiet(form(cfg, "catchability", "cpue", "estimated"))
  start <- cfg$parameters$init[cfg$parameters$parameter == "catchability"]
  x <- quiet(opal_fit(opal_obj(quiet(opal_setup(cfg, engine = "event_walk"))), newton_steps = 3))
  p <- x$fit$opt$par
  data.frame(form = form, true_omega = omega, stock = 280 * scale, sd = sd,
             omega = exp(p[["log_cpue_omega"]]),
             B0_ratio = if ("log_B0" %in% names(p)) exp(p[["log_B0"]]) / (660 * scale) else NA,
             q_over_start = exp(p[["log_cpue_q"]]) / start, gradient = max(abs(x$fit$opt$gradient %||% NA)))
}
`%||%` <- function(a, b) if (is.null(a)) b else a
forms <- c("centred", "power", "mean", "unfished")
exact <- do.call(rbind, lapply(forms, function(form) do.call(rbind, lapply(c(1, 0.7, 0.4, 1.6), function(o) {
  do.call(rbind, lapply(c(1, 1000), function(s) fit(form, o, s)))
}))))
# Data that say less: SD 0.3 and an error in the index.
error <- 0.3 * c(0.4, -1.1, 0.7, 0.9, -0.6)
weak <- do.call(rbind, lapply(forms, function(form) do.call(rbind, lapply(c(1, 1000), function(s) {
  fit(form, 0.7, s, sd = 0.3, error = error)
}))))
use("centred")
out <- rbind(exact, weak)
write.csv(out, "hyperstability.csv", row.names = FALSE)
options(width = 150)
print(out, digits = 4)
