# Step 3c: the default driver: nlminb on TMB's obj$fn/obj$gr from opal's default start (the stored opal_baseline_parameters, rdev_y at the stored deviations,
# sigma_R free from log(0.6)), bounds as given, no scaling, compression on, zero cells on; capped at 12 outer iterations (nlminb iter.max).
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
ITER <- as.integer(Sys.getenv("W_ITER", "12")); TAG <- "11-default-driver"
cat("zero-cell skip", getOption("opal.skip_zero_cells"), " iter cap", ITER, " load", load1(), "\n")
obj <- re_obj(P0); th0 <- obj$par; b <- re_bounds(obj); th0 <- pmin(pmax(th0, b$lower), b$upper)
csv <- file.path(OUT, paste0(TAG, "-trajectory.csv")); unlink(csv); t0 <- now(); ng <- 0L; nf <- 0L; lastf <- NA_real_
fn <- function(p) { nf <<- nf + 1L; lastf <<- obj$fn(p); lastf }
gr <- function(p) { ng <<- ng + 1L; g <- obj$gr(p); gp <- proj_grad(g, p, b)
  row <- data.frame(ng = ng, nf = nf, sec = round(now() - t0, 1), objective_last_fn = lastf, objective_best = obj$env$value.best, maxgr = max(abs(g)), maxgr_proj = max(abs(gp)), load = load1(), rss_mb = round(rss_mb()))
  write.table(row, csv, sep = ",", row.names = FALSE, col.names = !file.exists(csv), append = file.exists(csv)); saveRDS(list(par = p, ng = ng, sec = now() - t0), file.path(OUT, paste0(TAG, "-checkpoint.rds")))
  cat(sprintf("default gr %d fn %d %.0fs obj %.6f maxgr %.3g proj %.3g\n", ng, nf, now() - t0, lastf, max(abs(g)), max(abs(gp)))); flush.console(); g }
o <- nlminb(th0, fn, gr, lower = b$lower, upper = b$upper, control = list(iter.max = ITER, eval.max = 1000, trace = 1))
sec <- now() - t0; print(o[c("objective", "convergence", "iterations", "evaluations", "message")]); cat("sec", sec, " ng", ng, " nf", nf, "\n")
saveRDS(list(opt = o, sec = sec, ng = ng, nf = nf, names = names(th0), se_ref = NULL, load_end = load1(), full = obj$env$last.par.best), file.path(OUT, paste0(TAG, ".rds")))
