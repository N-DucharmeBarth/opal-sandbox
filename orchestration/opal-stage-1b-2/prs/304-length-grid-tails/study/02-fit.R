# Fits one model with one value of length_grid_tails on the new engine.
# Rscript 02-fit.R <case> <renormalise|accumulate> [<value whose stored fit gives the start>]
source("common.R")
a <- commandArgs(TRUE)
source("cases.R")
cfg <- with_tails(study_case(a[1]), a[2])
name <- function(tails, from = "") paste0("results/fits/", a[1], "-", tails, from, ".rds")
dir.create("results/fits", FALSE, TRUE)
said <- character()
s <- withCallingHandlers(opal_setup(cfg, engine = "event_walk"),
  message = function(m) { said <<- c(said, conditionMessage(m)); invokeRestart("muffleMessage") },
  warning = function(w) { said <<- c(said, conditionMessage(w)); invokeRestart("muffleWarning") })
cat(grep("grid|bins", said, value = TRUE), sep = "")
x <- quiet(opal_obj(hold_runaways(s, a[1])))
start <- if (length(a) > 2L) readRDS(name(a[3]))$par
time <- system.time(x <- quiet(opal_fit(x, control = list(eval.max = 3000, iter.max = 3000),
                                        newton_steps = 5, start = start)))[["elapsed"]]
obj <- quiet(opal_rtmb(opal_build(x)))
p <- x$fit$opt$par
invisible(obj$gr(p))
n <- 20L
gradient <- system.time(for (i in seq_len(n)) obj$gr(p * (1 + 1e-10 * i)))[["elapsed"]] / n
check <- capture.output(print(quiet(opal_check(x))))
# Standard errors without the parameters on a bound (their row of the Hessian says nothing) and only
# from a Hessian that is positive definite; without that there are none.
hessian <- obj$he(p)
free <- abs(diag(hessian)) > 1e-6
ev <- eigen(hessian[free, free], symmetric = TRUE, only.values = TRUE)$values
se <- if (min(ev) > 0) replace(rep(NA_real_, length(p)), free, sqrt(diag(solve(hessian[free, free]))))
r <- quiet(opal_report(x))
saveRDS(list(case = a[1], tails = a[2], par = p, objective = x$fit$opt$objective,
             gradient = max(abs(obj$gr(p))), check = check, se = se, eigenvalues = range(ev), report = r, seconds = time,
             gradient_ms = gradient * 1000, said = said, evaluations = x$fit$opt$evaluations),
        name(a[2], if (length(a) > 2L) "-from-other" else ""))
cat(sprintf("%s %s: objective %.6f, gradient %.2g, %.0f s, gradient %.1f ms\n", a[1], a[2],
            x$fit$opt$objective, max(abs(obj$gr(p))), time, gradient * 1000))
cat(check, sep = "\n")
