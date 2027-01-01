# What the setting changes when no parameter moves: every model at one set of values (its fit with
# "renormalise", the better of the two starts), run with each value. Rscript 06-same-parameters.R
source("common.R"); source("cases.R")
one <- function(case) {
  f <- Filter(file.exists, paste0("results/fits/", case, "-renormalise", c("", "-from-other"), ".rds"))
  fits <- lapply(f, readRDS)
  p <- fits[[which.min(vapply(fits, `[[`, 1, "objective"))]]$par
  r <- lapply(c(R = "renormalise", A = "accumulate"), function(t) {
    x <- quiet(opal_obj(opal_setup(with_tails(study_case(case), t), engine = "event_walk")))
    o <- quiet(opal_rtmb(opal_build(x)))
    c(ns$.opal_report_values(ns$.opal_numeric_pass(o$env$parList(p), x$engine_inputs), x$engine_inputs),
      objective = o$fn(p))
  })
  sr <- r$R$spawning_output; sa <- r$A$spawning_output; n <- length(sr)
  ur <- r$R$spawning_output_unfished; ua <- r$A$spawning_output_unfished
  data.frame(case = case, objective_a_minus_r = r$A$objective - r$R$objective,
             unfished_first_pct = 100 * (ua[1] / ur[1] - 1), SB_last_pct = 100 * (sa[n] / sr[n] - 1),
             SB_most_pct = max(abs(100 * (sa / sr - 1))),
             dynamic_last_r = sr[n] / ur[n], dynamic_last_a = sa[n] / ua[n])
}
cases <- c("opakapaka", "io_yft", "opal_baseline", "wcpo_bet", "npo_swo", "epo_bet", "opakapaka_ends_low",
           "opakapaka_starts_high", "io_yft_ends_low", "io_yft_starts_high")
d <- do.call(rbind, parallel::mclapply(cases, one, mc.cores = 2))
write.csv(d, "results/same-parameters.csv", row.names = FALSE)
print(d, digits = 3)
