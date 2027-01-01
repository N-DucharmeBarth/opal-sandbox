# Random recruitment deviations (Laplace): the two units are then different models, because the mean
# of the predictions depends on the deviations that are integrated out, with the centred q held.
# A real model in both units, without a prior or bounds on q. Each is started from the penalised estimates (the
# same point, q converted), then from the other's result, then from `n` jittered ones; the best is compared.
# Rscript 08-laplace.R <model> [<jittered starts>]
source("common.R")
a <- commandArgs(TRUE)
model <- a[1]
n <- if (length(a) > 1L) as.integer(a[2]) else 1L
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
uncentred <- function(cfg) quiet(setting(cfg, "catchability_unit", "uncentred"))
build <- function(cfg) opal_build(quiet(opal_obj(quiet(opal_setup(cfg, engine = "event_walk")))))
penalised <- quiet(opal_fit(build(cfg), control = list(eval.max = 3000, iter.max = 3000), newton_steps = 3))
cat("penalised objective", penalised$fit$opt$objective, "B0", exp(penalised$fit$opt$par[["log_B0"]]), "\n")
start_cfg <- quiet(init_from(cfg, penalised))
start_cfg$parameters$random[rdev & p$estimate] <- TRUE
configs <- list(centred = start_cfg, uncentred = uncentred(start_cfg))
runtimes <- lapply(configs, function(cfg) opal_rtmb(build(cfg)))
inputs <- lapply(configs, function(cfg) ns$.opal_object_inputs(quiet(opal_obj(quiet(opal_setup(cfg, engine = "event_walk"))))))
minimise <- function(r, start) {
  time <- system.time(o <- tryCatch({
    o <- stats::nlminb(start, r$fn, r$gr, control = list(eval.max = 600, iter.max = 400))
    stats::nlminb(o$par, r$fn, r$gr, control = list(eval.max = 600, iter.max = 400))
  }, error = function(e) NULL))[["elapsed"]]
  if (is.null(o)) return(NULL)
  o$gradient <- max(abs(r$gr(o$par)))
  o$at <- r$env$parList(o$par)
  cat(sprintf("  objective %.4f, gradient %.1e, %.0f s\n", o$objective, o$gradient, time))
  o
}
better <- function(a, b) if (is.null(b) || (!is.null(a) && a$objective <= b$objective)) a else b
best <- list()
for (u in names(runtimes)) {
  cat(u, "from the penalised estimates\n")
  best[[u]] <- minimise(runtimes[[u]], runtimes[[u]]$par)
}
centre <- function(u, at) ns$.opal_catchability_centres(at, inputs[[u]])
for (u in names(runtimes)) {
  other <- best[[setdiff(names(runtimes), u)]]
  cen <- centre(u, other$at)
  start <- other$par
  k <- which(names(start) == "log_cpue_q")
  start[k[cen$position]] <- start[k[cen$position]] + (if (u == "centred") 1 else -1) * cen$centre
  cat(u, "from the other's result\n")
  best[[u]] <- better(best[[u]], minimise(runtimes[[u]], start))
}
for (i in seq_len(n)) for (u in names(runtimes)) {
  set.seed(i)
  cat(u, "jittered", i, "\n")
  start <- best[[u]]$par + stats::runif(length(best[[u]]$par), -0.1, 0.1)
  best[[u]] <- better(best[[u]], minimise(runtimes[[u]], start))
}
out <- do.call(rbind, lapply(names(best), function(u) {
  o <- best[[u]]
  r <- runtimes[[u]]
  sd <- quiet(RTMB::sdreport(r, o$par))
  rep <- summary(sd, "report")
  dep <- rep[rownames(rep) == "static_depletion", , drop = FALSE]
  cen <- centre(u, o$at)
  log_q <- o$at$log_cpue_q[cen$position]
  sign <- if (u == "centred") c(-1, 0) else c(0, 1)
  at <- which(names(o$par) == "log_B0")
  data.frame(model = model, unit = u, objective = o$objective, gradient = o$gradient,
             positive = sd$pdHess, B0 = exp(o$par[[at]]), se_log_B0 = sqrt(sd$cov.fixed[at, at]),
             depletion = dep[nrow(dep), 1], se_depletion = dep[nrow(dep), 2],
             q = paste(signif(exp(log_q + sign[1] * cen$centre), 5), collapse = " "),
             q_centred = paste(signif(exp(log_q + sign[2] * cen$centre), 5), collapse = " "),
             se_log_q = paste(signif(sqrt(diag(sd$cov.fixed)[names(o$par) == "log_cpue_q"]), 3),
                              collapse = " "))
}))
write.csv(out, sprintf("laplace-%s.csv", model), row.names = FALSE)
print(t(out), quote = FALSE)
