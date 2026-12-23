# Worker D: Laplace fit driver = K's k/fit.R (penalised fit, Laplace warm start with nlminb(scale = 1/SE),
# sigma_R in [log 0.1, log 2]) plus: a wall-clock cap (D_CAP_MIN; the best point so far is kept and the
# diagnostics run there), up to D_POLISH Newton polish steps (default 3; each accepted only if the objective
# does not rise), and output under d/output.
#   Rscript --no-init-file fit.R <lib> <model> <label> [option=value ...]
# K_SIGMA=map keeps the model's map of log_sigma_r (WCPO: fixed at 0.6); K_RDEV_MAP=year4 with rdev=matrix.
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]
.libPaths(c(lib, .libPaths()))
for (a in args[-(1:3)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
D_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/f"
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
compress <- proto_compress(); it_max <- as.integer(Sys.getenv("K_ITER", "300"))
cap_s <- 60 * as.numeric(Sys.getenv("D_CAP_MIN", "100000")); t_start <- now()
inp <- proto_inputs(model)
re_name <- intersect(c("rdev_z", "rdev_y"), names(inp$parameters))[1]
bnd <- function(obj, laplace) {
  nm <- names(obj$par); L <- rep(-Inf, length(nm)); U <- rep(Inf, length(nm))
  b <- inp$bounds
  if (!is.null(b) && !is.null(b$lower)) {
    for (p in unique(nm)) {
      ix <- which(nm == p); bx <- which(names(b$lower) == p)
      if (length(bx) == length(ix)) { L[ix] <- b$lower[bx]; U[ix] <- b$upper[bx] }
    }
  }
  if (laplace) { s <- nm == "log_sigma_r"; L[s] <- log(0.1); U[s] <- log(2) }
  list(lower = L, upper = U)
}
res <- list(model = model, label = label, options = proto_options_string(), compress = compress, load_start = load1(),
            lib_sha = system2("git", c("-C", "/home/user/opal", "rev-parse", "--short", "HEAD"), stdout = TRUE))
out_file <- file.path(D_DIR, "output", sprintf("fit-%s-%s.rds", model, label))
# 1. penalised
t0 <- now(); po <- proto_obj(inp); b1 <- bnd(po, FALSE)
o1 <- nlminb(po$par, po$fn, po$gr, lower = b1$lower, upper = b1$upper, control = list(iter.max = it_max, eval.max = 2 * it_max))
res$pen_s <- now() - t0; res$pen_objective <- o1$objective; res$pen_iter <- o1$iterations; res$pen_msg <- o1$message
P <- po$env$parList(o1$par)
H <- po$he(o1$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE)
ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values); se_pen <- sqrt(diag(V))
# 2. Laplace, with the cap: fn/gr wrappers keep the best point and stop the optimiser after cap_s
inp2 <- inp; inp2$parameters <- P
# Re-stamp with the Laplace stage's map (D): with fixed = TRUE the record holds the values of every mapped
# parameter as constants, so freeing log_sigma_r after stamping would leave sigma_R fixed (zero gradient; k/fit.R).
if (!is.null(inp$data$opal_proto) && Sys.getenv("K_SIGMA", "free") != "map") {
  M_lap <- inp$map; M_lap$log_sigma_r <- NULL
  d0 <- inp$data; d0$opal_proto <- NULL
  inp2$data <- opal:::opal_proto_stamp_data(d0, M_lap, P)
}
res$sigma_r_constant <- "log_sigma_r" %in% names(inp2$data$opal_proto$fixed_values)
orr <- proto_obj(inp2, random = TRUE, keep_sigma_map = Sys.getenv("K_SIGMA", "free") == "map")
res$n_random <- length(orr$env$random); res$n_fixed <- length(orr$par)
th <- names(orr$par); pn <- names(po$par); se <- rep(0.1, length(th))
fix_pen <- which(pn != re_name)
m <- match(th, pn[fix_pen]); se[!is.na(m)] <- se_pen[fix_pen][m[!is.na(m)]]
b2 <- bnd(orr, TRUE); start <- pmin(pmax(orr$par, b2$lower), b2$upper)
# D_START: warm start of the Laplace stage from the best point saved by an earlier (capped) run, matched by name
if (nzchar(Sys.getenv("D_START"))) {
  prev <- readRDS(Sys.getenv("D_START")); bp <- prev$best$par %||% prev$par
  for (nm in unique(names(start))) { i <- which(names(start) == nm); j <- which(names(bp) == nm); if (length(i) == length(j)) start[i] <- bp[j] }
  start <- pmin(pmax(start, b2$lower), b2$upper); res$warm_start <- Sys.getenv("D_START")
}
best <- list(f = Inf, par = start); n_fn <- 0; n_gr <- 0; trace <- list()
fn_w <- function(p) {
  if (now() - t_start > cap_s) stop("D_CAP reached")
  f <- orr$fn(p); n_fn <<- n_fn + 1
  if (is.finite(f) && f < best$f) best <<- list(f = f, par = p)
  f
}
gr_w <- function(p) {
  if (now() - t_start > cap_s) stop("D_CAP reached")
  g <- orr$gr(p); n_gr <<- n_gr + 1
  trace[[length(trace) + 1]] <<- c(t = now() - t_start, f = orr$fn(p), maxg = max(abs(g)), load = load1())
  if (n_gr %% 5 == 0) saveRDS(list(res = res, best = best, trace = do.call(rbind, trace)), out_file)
  g
}
t0 <- now()
o2 <- tryCatch(nlminb(start, fn_w, gr_w, scale = 1 / se, lower = b2$lower, upper = b2$upper,
                      control = list(iter.max = it_max, eval.max = 2 * it_max)),
               error = function(e) list(par = best$par, objective = best$f, iterations = NA, message = conditionMessage(e)))
res$lap_s <- now() - t0; res$lap_objective <- o2$objective; res$lap_iter <- o2$iterations; res$lap_msg <- o2$message
res$lap_fn_calls <- n_fn; res$lap_gr_calls <- n_gr
g <- as.numeric(orr$gr(o2$par)); res$lap_maxgrad <- max(abs(g))
# 3. Newton polish (up to D_POLISH steps; finite-difference Hessian of the Laplace gradient), gradient, pdHess
par_fin <- o2$par; f_fin <- orr$fn(par_fin); res$polish_steps <- 0
t0 <- now()
for (k in seq_len(as.integer(Sys.getenv("D_POLISH", "3")))) {
  g <- as.numeric(orr$gr(par_fin)); if (max(abs(g)) < 1e-4) break
  Hl <- optimHess(par_fin, orr$fn, orr$gr); step <- tryCatch(solve(Hl, g), error = function(e) NULL)
  if (is.null(step)) break
  par_pol <- pmin(pmax(par_fin - step, b2$lower), b2$upper); f_pol <- orr$fn(par_pol)
  if (is.finite(f_pol) && f_pol <= f_fin + 1e-8) { par_fin <- par_pol; f_fin <- f_pol; res$polish_steps <- k } else break
}
res$polish_s <- now() - t0
gf <- as.numeric(orr$gr(par_fin)); res$final_objective <- orr$fn(par_fin); res$final_maxgrad <- max(abs(gf))
sd <- if (Sys.getenv("D_SKIP_SD", "0") == "1") NULL else tryCatch(RTMB::sdreport(orr, par.fixed = par_fin), error = function(e) NULL)   # F: D_SKIP_SD=1 skips the pdHess (about 2 n_fixed gradient calls)
res$pdHess <- if (is.null(sd)) NA else sd$pdHess
rep <- orr$report(orr$env$last.par.best)
res$B0 <- rep$B0; dep <- rep$static_depletion_y %||% (rep$spawning_biomass_y / rep$B0); res$depletion_final <- utils::tail(dep, 1)
res$sigma_r <- exp(orr$env$parList(par_fin)$log_sigma_r)
res$converged <- isTRUE(res$final_maxgrad < 1e-3) && isTRUE(res$pdHess)
res$total_s <- now() - t_start; res$load_end <- load1()
saveRDS(list(res = res, par = par_fin, opt = o2, pen = o1, trace = do.call(rbind, trace), sd = sd), out_file)
row <- as.data.frame(res); print(t(row))
