# The condition of the decision of 2026-12-31: with one estimated q for each index and omega estimated,
# the results do not depend on what hyperstability is relative to. A real model with no prior on
# q and no bounds on it, fitted centred, relative to the unfished stock (opal's "uncentred"), and relative to the
# mean of what the index sees (only here). Each from the model's own start, and from the estimates of each
# other form (q converted), because a model can have several optima; the best is compared. Rscript 05-condition.R <model>
source("common.R")
model <- commandArgs(TRUE)[1]
original <- ns$.opal_index_expected
relative_to_mean <- function(vulnerable, parameters, inputs, unfished = NULL) {
  r <- inputs$index_records
  group <- factor(r$index, unique(r$index))
  "[<-" <- RTMB::ADoverload("[<-")
  v <- 0 * vulnerable
  for (i in levels(group)) v[group == i] <- mean(vulnerable[group == i])
  original(vulnerable, parameters, inputs, v)
}
cfg <- study_config(model)
p <- cfg$parameters
q <- p$parameter == "catchability"
omega <- p$parameter == "index_hyperstability"
p$prior[q] <- "none"
p$prior_par1[q] <- p$prior_par2[q] <- NA_real_
p$lower[q] <- 0
p$upper[q] <- Inf
p$estimate[omega] <- TRUE
p$lower[omega] <- 0.05
p$upper[omega] <- 5
cfg$parameters <- p
uncentred <- quiet(setting(cfg, "catchability_unit", "uncentred"))
forms <- list(centred = list(cfg = cfg, expected = original),
              unfished = list(cfg = uncentred, expected = original),
              mean = list(cfg = uncentred, expected = relative_to_mean))
# The tapes that opal keeps are of the function that was there before.
use <- function(form) {
  assignInNamespace(".opal_index_expected", forms[[form]]$expected, "opal")
  opal_clear_cache()
}
objects <- lapply(forms, function(f) {
  quiet(opal_obj(quiet(opal_setup(f$cfg, engine = "event_walk"))))
})
# The log predictions of a form without its q, by record.
seen <- function(form, at) {
  use(form)
  on.exit(use("centred"))
  inputs <- ns$.opal_object_inputs(objects[[form]])
  at$log_cpue_q <- 0 * at$log_cpue_q
  walk <- ns$.opal_engine(at, inputs)
  ns$.opal_index_expected(walk$vulnerable, at, inputs, walk$vulnerable_unfished)$mean
}
fit <- function(form, start = NULL) {
  # Calculated before use(): converted() changes the form too.
  force(start)
  use(form)
  on.exit(use("centred"))
  x <- quiet(opal_fit(objects[[form]], control = list(eval.max = 4000, iter.max = 4000),
                      newton_steps = 5, start = start))
  runtime <- opal_rtmb(x, fresh = TRUE)
  inputs <- ns$.opal_object_inputs(x)
  at <- x$fit$parameters
  walk <- ns$.opal_engine(at, inputs)
  par <- x$fit$opt$par
  list(form = form, par = par, at = at, objective = x$fit$opt$objective,
       gradient = max(abs(runtime$gr(par))),
       stock = walk$spawning_output,
       predicted = ns$.opal_index_expected(walk$vulnerable, at, inputs, walk$vulnerable_unfished)$mean)
}
# The estimates of `from` with q in the form `to`: the same predictions.
converted <- function(from, to) {
  r <- objects[[to]]$engine_inputs$index_records
  first <- !duplicated(r$index)
  par <- from$par
  shift <- (seen(from$form, from$at) - seen(to, from$at))[first]
  k <- which(names(par) == "log_cpue_q")
  stopifnot(identical(length(k), sum(first)))
  # One version for an index, in the order of the vector.
  values <- objects[[to]]$engine_inputs$version_values
  position <- values$position[match(r$catchability[first], values$version)]
  par[k[position]] <- par[k[position]] + shift
  par
}
own <- lapply(stats::setNames(nm = names(forms)), fit)
value_at <- function(form, par) {
  force(par)
  use(form)
  on.exit(use("centred"))
  as.numeric(opal_rtmb(objects[[form]], fresh = TRUE)$fn(par))
}
lowest <- own[[which.min(vapply(own, `[[`, 1, "objective"))]]
again <- lapply(stats::setNames(nm = names(forms)), function(to) {
  if (to == lowest$form) lowest else fit(to, converted(lowest, to))
})
row <- function(b, a, from) {
  data.frame(model = model, form = b$form, start = from, objective = b$objective,
             gradient = b$gradient, B0 = exp(b$at$log_B0),
             omega = paste(signif(exp(b$at$log_cpue_omega), 5), collapse = " "),
             q = paste(signif(exp(b$at$log_cpue_q), 4), collapse = " "),
             objective_change = b$objective - a$objective,
             objective_there = value_at(b$form, converted(a, b$form)) - a$objective,
             stock_change = max(abs(b$stock / a$stock - 1)),
             omega_change = max(abs(exp(b$at$log_cpue_omega - a$at$log_cpue_omega) - 1)),
             prediction_change = max(abs(b$predicted - a$predicted)))
}
out <- rbind(do.call(rbind, lapply(own, row, lowest, "own")),
             do.call(rbind, lapply(again, row, lowest, paste("estimates of", lowest$form))))
write.csv(out, sprintf("condition-%s.csv", model), row.names = FALSE)
print(t(out), quote = FALSE)
