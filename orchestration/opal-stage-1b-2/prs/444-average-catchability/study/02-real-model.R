# A real model with random recruitment deviations (Laplace), without a prior on q, fitted with opal_fit() in one form:
# "centred" or "uncentred" without averaging, "averaged" (uncentred, the default) or "averaged-centred". Estimates,
# standard errors, time and memory. One form for each run, so that the memory is that of the form.
# Rscript 02-real-model.R <model> <form>
source("common.R")
a <- commandArgs(TRUE)
model <- a[1]
form <- a[2]
start <- sprintf("/tmp/start-444-%s.rds", model)
cfg <- study_config(model)
p <- cfg$parameters
q <- p$parameter == "catchability"
p$prior[q] <- "none"
p$prior_par1[q] <- p$prior_par2[q] <- NA_real_
p$lower[q] <- 0
p$upper[q] <- Inf
rdev <- p$parameter == "recruitment_deviation"
p$init[p$parameter == "recruitment_bias_adjustment" & p$index %in% p$index[rdev & p$estimate]] <- 1
cfg$parameters <- p
object <- function(cfg) opal_build(quiet(opal_obj(quiet(opal_setup(cfg, engine = "event_walk")))))
# The same start for every form: the penalised fit.
if (form == "start") {
  x <- quiet(opal_fit(object(cfg), newton_steps = 3, check = FALSE))
  saveRDS(quiet(init_from(cfg, x)), start)
  quit("no")
}
cfg <- readRDS(start)
cfg$parameters$random[rdev & p$estimate] <- TRUE
if (!form %in% c("centred", "averaged-centred")) cfg <- quiet(setting(cfg, "catchability_unit", "uncentred"))
average <- c(centred = "no", uncentred = "no", averaged = "auto", `averaged-centred` = "yes")[[form]]
cfg <- setting(cfg, "average_catchability", average)
x <- object(cfg)
time <- system.time(x <- quiet(opal_fit(x, n_passes = 3, check = FALSE)))[["elapsed"]]
r <- opal_rtmb(x)
one <- system.time(for (i in 1:5) r$gr(x$fit$opt$par + 1e-4 * i))[["elapsed"]] / 5
memory <- as.numeric(sub("\\D*(\\d+).*", "\\1", grep("VmHWM", readLines("/proc/self/status"), value = TRUE))) / 1024
e <- as.data.frame(opal_estimates(x))
e <- e[e$parameter %in% c("B0", "catchability"), ]
sd <- RTMB::sdreport(r)
out <- data.frame(model = model, form = form, objective = x$fit$opt$objective,
                  gradient = max(abs(r$gr(x$fit$opt$par))), positive = sd$pdHess,
                  parameter = e$label, estimate = e$estimate, se = e$se,
                  evaluations = sum(vapply(x$fit$passes %||% list(x$fit$opt), function(o) sum(o$evaluations), 1)),
                  seconds_fit = time, seconds_gradient = one, memory_mb = memory)
write.csv(out, sprintf("results/real-%s-%s.csv", model, form), row.names = FALSE)
print(out, digits = 8)
