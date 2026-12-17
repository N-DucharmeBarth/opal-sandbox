# MCMC follow-up, step 1: short NUTS runs with the solver switch off and on (timing).
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
x <- stored_fit(); d <- x$data; fw <- readRDS(file.path(OUT, "02-draws-path.rds"))$fw
mk <- function(switch) { xx <- x
  if (switch) { xx$data$msy_switch <- 1; xx$data$msy_fleet_weights <- fw; xx$data$msy_start <- 0.05
    xx$data$msy_nsteps <- 6; xx$data$msy_deriv <- "ad" }
  opal:::.opal_obj_make_runtime(xx) }
run <- function(o, warm, n, seed = 1) {
  t <- system.time(f <- SparseNUTS::sample_snuts(o, num_samples = n, num_warmup = warm, chains = 2, cores = 2,
     init = "last.par.best", metric = "dense", skip_optimization = FALSE, Qinv = Sigma, seed = seed, refresh = 0, print = FALSE, skip_monitor = TRUE))[["elapsed"]]
  list(sec = t, fit = f) }
H <- readRDS(file.path(OUT, "hessian.rds"))$H; Sigma <- solve(H); Sigma <- (Sigma + t(Sigma)) / 2
res <- list()
for (sw in 0:1) { o <- mk(sw); r <- run(o, 50, 50); res[[as.character(sw)]] <- r$sec
  cat(sprintf("switch %d: %.1fs for 2 chains x (50 warmup + 50)\n", sw, r$sec)); flush.console() }
saveRDS(res, file.path(OUT, "04-mcmc-timing.rds"))
