# Fits of one model with priors on the uncentred catchability: none, SD 5 and SD 1.5, each centred
# on the start; without a prior on B0 and with the default one (SD 1); and the start of B0, on which
# the centres of both depend, at that of opal_config()'s rule, or 3 times higher or lower.
# With a third argument the likelihoods of the indices and compositions get that weight: a stock of
# which the data say little.
# Rscript 01-fit.R <model> <times the rule's B0> [<weight of the data>]
source("common.R")
a <- commandArgs(TRUE)
times <- as.numeric(a[2])
base <- study_config(a[1])
if (length(a) > 2L) {
  data <- base$likelihood$component %in% c("index", "length_composition", "weight_composition")
  base$likelihood$lambda[data] <- as.numeric(a[3]) * base$likelihood$lambda[data]
}
base$outputs$adreport <- base$outputs$quantity == "static_depletion"
rows <- function(cfg, name) cfg$parameters$parameter == name
set_prior <- function(cfg, name, sd) {
  if (is.na(sd)) quiet(priors(cfg, name, prior = "none")) else
    quiet(priors(cfg, name, prior = "lognormal", par1 = "init", par2 = sd))
}
base <- set_prior(set_prior(base, "catchability", NA), "B0", NA)
# The first fit starts at the values of the source, the same for each start of B0.
source_values <- quiet(setting(base, "catchability_unit", "uncentred"))
start_par <- opal_rtmb(opal_build(quiet(opal_obj(opal_setup(source_values, engine = "event_walk")))))$par
base$parameters$origin[rows(base, "B0")] <- "data"
base <- quiet(ns$.opal_config_b0(base)$cfg)
base$parameters$init[rows(base, "B0")] <- times * base$parameters$init[rows(base, "B0")]
# The start of opal_config(): the level of each index over the unfished stock. Without bounds, so that only priors act.
base$settings$value[base$settings$setting == "catchability_unit"] <- list("uncentred")
for (index in unique(base$data$indices$index)) {
  base <- quiet(form(base, "catchability", index, "estimated"))
}
q <- rows(base, "catchability")
base$parameters$lower[q] <- 0
base$parameters$upper[q] <- Inf
start_q <- base$parameters$init[q]

fit_one <- function(sd_q, sd_B0, start) {
  cfg <- set_prior(set_prior(base, "catchability", sd_q), "B0", sd_B0)
  x <- quiet(opal_obj(opal_setup(cfg, engine = "event_walk")))
  time <- system.time(x <- quiet(opal_fit(x, control = list(eval.max = 4000, iter.max = 4000),
                                          newton_steps = 3, start = start)))[["elapsed"]]
  runtime <- opal_rtmb(opal_build(x))
  p <- x$fit$opt$par
  sd <- quiet(RTMB::sdreport(runtime, p))
  gradient <- max(abs(runtime$gr(p)))
  last <- length(sd$value)
  at <- which(names(p) == "log_B0")
  q <- quiet(opal_catchability(x))$q
  list(par = p, table = data.frame(
    model = a[1], times = times,
    weight = if (length(a) > 2L) as.numeric(a[3]) else 1, sd_q = sd_q, sd_B0 = sd_B0, n_index = length(q),
    objective = x$fit$opt$objective, gradient = gradient, positive = sd$pdHess,
    check = sub(" *[|].*", "", sub("Fit check: ", "", grep("^Fit check", capture.output(
      print(quiet(opal_check(x)))), value = TRUE)[1])),
    start_B0 = base$parameters$init[rows(base, "B0")], B0 = exp(p[[at]]),
    se_log_B0 = sqrt(sd$cov.fixed[at, at]), depletion = unname(sd$value[last]),
    se_depletion = sd$sd[last], q_over_start = paste(signif(q / start_q, 3), collapse = " "),
    seconds = time))
}
first <- fit_one(NA, NA, start_par)
out <- list(first$table)
for (sd_B0 in c(NA, 1)) for (sd_q in c(NA, 5, 1.5)) {
  if (is.na(sd_B0) && is.na(sd_q)) next
  out[[length(out) + 1L]] <- fit_one(sd_q, sd_B0, first$par)$table
}
dir.create("results", FALSE)
out <- do.call(rbind, out)
write.csv(out, sprintf("results/%s.csv", paste(a, collapse = "-")), row.names = FALSE)
print(out)
