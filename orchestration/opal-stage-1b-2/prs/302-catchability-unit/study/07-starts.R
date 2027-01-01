# npo-swo, which has many optima: the objective reached from many starts in both units, with
# hyperstability 1 and no prior or bounds on q. "uncentred, same start": q converted from the
# centred default start, so that both begin at the same predictions. Rscript 07-starts.R
source("common.R")
s <- readLines("06-optima.R")
model <- "npo_swo"
eval(parse(text = s[grep("^base <-", s):(grep("^out <- NULL", s) - 1L)]))
same <- configs$default$centred
q <- row(same, "catchability")
# 1e-5 off the default start, so that setting() converts it instead of taking the default start of the unit.
same$parameters$init[q] <- same$parameters$init[q] * (1 + 1e-5)
cases <- list(centred = configs$default$centred, "uncentred, default" = configs$default$uncentred,
              "uncentred, same start" = unit(same))
out <- NULL
for (scale in c(0.1, 0.5)) for (name in names(cases)) {
  x <- opal_build(quiet(opal_obj(quiet(opal_setup(free_q(cases[[name]]), engine = "event_walk")))))
  m <- quiet(opal_multistart(x, opal_jitter(x, n = 30, seed = 2, scale = scale), control = control,
                             newton_steps = 3))
  out <- rbind(out, data.frame(scale = scale, case = name, m$table[c("start", "objective")]))
}
write.csv(out, "starts-npo_swo.csv", row.names = FALSE)
print(aggregate(objective ~ case + scale, out, function(o) {
  round(c(lowest = min(o), quarter = quantile(o, 0.25, names = FALSE), median = median(o)), 1)
}))
wide <- reshape(out, idvar = c("scale", "start"), timevar = "case", direction = "wide")
for (name in names(cases)[-1L]) {
  d <- wide[[paste0("objective.", name)]] - wide$objective.centred
  cat(name, ": lower than centred", sum(d < -0.001), ", higher", sum(d > 0.001), ", same",
      sum(abs(d) <= 0.001), "of", length(d), "starts\n")
}
