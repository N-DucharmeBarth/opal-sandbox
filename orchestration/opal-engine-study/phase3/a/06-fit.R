# Step 6: Laplace fit. Rscript 06-fit.R <model> <state> [label]; sigma_R at the model's map (0.6 for io-yft).
args <- commandArgs(TRUE); model <- args[1]; state <- args[2]; label <- if (length(args) >= 3) args[3] else ""
.libPaths(c("/home/user/lib-proto", .libPaths()))
A <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/a"
source(file.path(A, "common.R"))
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
set_compress(state != "random")
options(opal.proto.fixed = TRUE, opal.proto.sel = "batched", opal.proto.zero_cells = TRUE, opal.proto.dyn = "lean",
        opal.proto.dyn_skip0 = TRUE, opal.proto.lik = "lean")
if (model == "opaka") options(opal.proto.fixed = FALSE)   # opaka's small; keep dev forms except state
inp <- state_inputs(model, state)
if (state == "deterministic") inp$random <- "rdev_y"
o <- state_obj(inp, TRUE)
n_it <- 0L
fn <- function(p) { v <- o$fn(p); if (!is.finite(v)) 1e10 else v }
gr <- function(p) { n_it <<- n_it + 1L; g <- o$gr(p); g[!is.finite(g)] <- 0; g }
lo <- rep(-Inf, length(o$par)); hi <- rep(Inf, length(o$par))
i <- names(o$par) == "log_sigma_N"; lo[i] <- log(0.005); hi[i] <- log(1.5)
t0 <- proc.time()[[3]]; l0 <- load1()
fit <- nlminb(o$par, fn, gr, lower = lo, upper = hi, control = list(iter.max = as.integer(Sys.getenv("K_ITER", "300")), eval.max = 500))
tt <- proc.time()[[3]] - t0
g <- o$gr(fit$par); H <- try(optimHess(fit$par, fn, gr), silent = TRUE)
pd <- if (inherits(H, "try-error")) NA else all(eigen(H, symmetric = TRUE, only.values = TRUE)$values > 0)
est <- fit$par
full <- o$env$last.par.best
rep <- o$report(full)
nm <- names(est)
B0 <- exp(est[["log_B0"]])
N <- rep$number_ysa; sp <- as.numeric(rep$spawning_potential_a); n_year <- inp$data$n_year
ssb <- sapply(seq_len(n_year), function(y) sum(N[y, 1, ] * sp))
out <- data.frame(model = model, state = state, label = label, iterations = fit$iterations, gr_calls = n_it, time_s = tt,
  convergence = fit$convergence, message = fit$message, objective = fit$objective, max_abs_grad = max(abs(g)), pdHess = pd,
  B0 = B0, depletion_last = ssb[n_year] / B0, depletion_first = ssb[1] / B0,
  log_sigma_N = if ("log_sigma_N" %in% nm) est[["log_sigma_N"]] else NA,
  load_start = l0, load_end = load1(), peak_mb = hwm_mb(), n_random = length(o$env$random))
print(t(out))
f <- file.path(A, "output", "fit.csv")
old <- if (file.exists(f)) read.csv(f) else NULL
write.csv(if (is.null(old)) out else merge(old, out, all = TRUE, sort = FALSE), f, row.names = FALSE)
saveRDS(list(par = est, ssb = ssb, B0 = B0, rep_number = N), file.path(A, "output", sprintf("fit-%s-%s.rds", model, state)))
