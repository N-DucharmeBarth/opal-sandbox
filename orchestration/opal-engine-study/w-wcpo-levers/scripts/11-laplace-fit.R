# Step 2: Laplace fit of WCPO bigeye with driver (d): rdev_y random, log sigma_R estimated (log 0.1 .. log 2), bias_adj_y = 1 (the model default),
# warm start at the penalised fit (fixed effects, rdev_y as the random effects' start), nlminb(scale = 1/SE), exact bounds, TMB's own inner solver,
# Hessian compression on, zero-cell skip on. One CSV row per gradient call; checkpoint of the fixed effects after each.
source("/home/user/wt-w/orchestration/opal-engine-study/w-wcpo-levers/scripts/11-common.R")
CAP <- as.numeric(Sys.getenv("W_CAP", "10800")); TAG <- Sys.getenv("W_TAG", "11-laplace-d")
cat("zero-cell skip", getOption("opal.skip_zero_cells"), " compress", Sys.getenv("W_COMPRESS", "1"), " cap s", CAP, " load", load1(), "\n")
pen <- readRDS(file.path(OUT, "11-pen-summary.rds")); P <- pen$parameters
obj <- re_obj(P); th0 <- obj$par; b <- re_bounds(obj); stopifnot(all(th0 >= b$lower - 1e-8 & th0 <= b$upper + 1e-8)); th0 <- pmin(pmax(th0, b$lower), b$upper)
se <- scale_se(P, obj); if (nzchar(Sys.getenv("W_SECAP"))) { se <- pmin(se, as.numeric(Sys.getenv("W_SECAP"))); cat("SE capped at", Sys.getenv("W_SECAP"), "(variant d-prime, not the brief)\n") }; cat("n fixed (outer)", length(th0), " n random", length(obj$env$random), "\nSE range", range(se), "\n")
start_res <- if (file.exists(file.path(OUT, paste0(TAG, "-checkpoint.rds")))) readRDS(file.path(OUT, paste0(TAG, "-checkpoint.rds"))) else NULL
if (!is.null(start_res) && identical(Sys.getenv("W_RESUME"), "1")) { th0 <- start_res$par; cat("resuming from checkpoint\n") }
csv <- file.path(OUT, paste0(TAG, "-trajectory.csv")); if (!identical(Sys.getenv("W_RESUME"), "1")) unlink(csv)
t0 <- now(); ng <- 0L; nf <- 0L; lastf <- NA_real_; capped <- FALSE; rss_peak <- 0
chk <- function() if (now() - t0 > CAP) { capped <<- TRUE; stop("cap") }
fn <- function(p) { chk(); nf <<- nf + 1L; lastf <<- obj$fn(p); lastf }
gr <- function(p) { chk(); ng <<- ng + 1L; g <- obj$gr(p); gp <- proj_grad(g, p, b); rss_peak <<- max(rss_peak, rss_mb())
  row <- data.frame(ng = ng, nf = nf, sec = round(now() - t0, 1), objective_last_fn = lastf, objective_best = obj$env$value.best, maxgr = max(abs(g)), maxgr_proj = max(abs(gp)),
                    log_B0 = p[names(p) == "log_B0"], log_sigma_r = p[names(p) == "log_sigma_r"], load = load1(), rss_mb = round(rss_mb()))
  write.table(row, csv, sep = ",", row.names = FALSE, col.names = !file.exists(csv), append = file.exists(csv))
  saveRDS(list(par = p, full = obj$env$last.par.best, ng = ng, sec = now() - t0), file.path(OUT, paste0(TAG, "-checkpoint.rds")))
  cat(sprintf("d gr %d fn %d %.0fs obj %.6f best %.6f maxgr %.3g proj %.3g sigma_R %.4f\n", ng, nf, now() - t0, lastf, obj$env$value.best, max(abs(g)), max(abs(gp)), exp(row$log_sigma_r))); flush.console(); g }
o <- tryCatch(nlminb(th0, fn, gr, lower = b$lower, upper = b$upper, scale = 1 / se, control = list(iter.max = 500, eval.max = 1000, trace = 1)), error = function(e) conditionMessage(e))
fin <- is.list(o); sec <- now() - t0
cat("finished:", fin, " capped:", capped, " sec", sec, " gradient calls", ng, " fn calls", nf, "\n"); if (fin) print(o[c("objective", "convergence", "iterations", "evaluations", "message")]) else print(o)
par <- if (fin) o$par else readRDS(file.path(OUT, paste0(TAG, "-checkpoint.rds")))$par
res <- list(finished = fin, capped = capped, sec = sec, iterations = if (fin) o$iterations else NA, evaluations = if (fin) o$evaluations else NULL, convergence = if (fin) o$convergence else NA,
            message = if (fin) o$message else o, objective = if (fin) o$objective else lastf, par = par, full = obj$env$last.par.best, ng = ng, nf = nf, load_end = load1(), rss_peak_mb = rss_peak, hwm_mb = hwm_mb(),
            names = names(th0), bounds = b, se_scale = se)
saveRDS(res, file.path(OUT, paste0(TAG, ".rds")))
