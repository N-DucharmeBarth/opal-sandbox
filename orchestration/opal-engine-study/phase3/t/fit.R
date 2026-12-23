# Worker T: one timed fit.  Rscript --no-init-file fit.R <lib> <model> <fit> <driver> <optset> <label> [key=value ...]
#   model  : ioyft | wcpo
#   fit    : pen (fixed-effects, penalised) | lap (rdev random, sigma_R estimated in [0.1, 2])
#   driver : default | fast        (lap only; pen is always nlminb from the stored start)
#   optset : dev | walk | rec      dev = the library's own forms (options not set; with rdev=matrix on the prototype
#            library for WCPO per-year deviations), walk = prototype library, dyn = walk only (reference for
#            per-step selectivity), rec = D's recommended combination (below)
# Keys: cap_min (wall cap of the whole run, default none), it_max (nlminb iter.max, default 300), rdev=year4 (per-year
#       deviation map, prototype library), selstep=1 (C's per-step selectivity multiplier, prototype library).
# Default driver: nlminb on TMB's fn/gr from the stored start (rdev at the stored values, sigma_R from log 0.6), the
#   model's bounds (+ sigma_R in [log 0.1, log 2]), no scaling, compression on.
# Fast driver ("driver d"): penalised fit -> warm start; nlminb(scale = 1/SE) with SE from the penalised joint Hessian;
#   exact bounds; compression on; final gradient check (one restart from the end point when the projected max gradient
#   exceeds 1e-2).  Its time includes the penalised stage and the Hessian.
# Recommended combination ("rec", D, results.md): catch = pope_cap_scalar, lik = lean, dyn = ops, fixed = TRUE,
#   sel = batched, zero_cells = TRUE, dyn_skip0 = FALSE (the unfished trajectory is kept; project lead).
a <- commandArgs(TRUE)
lib <- a[1]; model <- a[2]; fit <- a[3]; driver <- a[4]; optset <- a[5]; label <- a[6]
kv <- list(); for (x in a[-(1:6)]) { p <- strsplit(x, "=", fixed = TRUE)[[1]]; kv[[p[1]]] <- p[2] }
.libPaths(c(lib, .libPaths()))
T_DIR <- "/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/t"
`%||%` <- function(a, b) if (is.null(a)) b else a
cap_s <- 60 * as.numeric(kv$cap_min %||% 1e9); it_max <- as.integer(kv$it_max %||% 300)
setopt <- function(...) { o <- list(...); names(o) <- paste0("opal.proto.", names(o)); do.call(options, o) }
if (optset == "rec") setopt(catch = "pope_cap_scalar", lik = "lean", dyn = "ops", fixed = TRUE, sel = "batched", zero_cells = TRUE, dyn_skip0 = FALSE)
if (optset == "walk") setopt(dyn = "walk")
if (!is.null(kv$rdev)) setopt(rdev = "matrix")
Sys.setenv(K_RDEV_MAP = if (!is.null(kv$rdev)) kv$rdev else "identity")
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
hwm_mb <- function() { l <- readLines("/proc/self/status"); as.numeric(sub("[^0-9]*([0-9]+).*", "\\1", l[grepl("^VmHWM", l)])) / 1024 }
cores <- as.integer(system("nproc", intern = TRUE)); mem_gb <- round(as.numeric(system("awk '/MemTotal/{print $2}' /proc/meminfo", intern = TRUE)) / 1048576, 1)
invisible(capture.output(TMB::config(tmbad.sparse_hessian_compress = 1L, DLL = "RTMB")))   # compression on in every row
t_start <- now()
loads <- c(load1())
inp <- proto_inputs(model)
if (!is.null(kv$selstep)) {   # C's per-step selectivity multiplier (D's cell.R); stamps again after the data change
  d <- inp$data; fy <- seq_len(d$n_year); mult <- array(1, c(d$n_fishery, d$n_year, d$n_age))
  for (f in seq_len(d$n_fishery)) for (ag in seq_len(d$n_age)) mult[f, , ag] <- 1 + 0.2 * sin(2 * pi * fy / 40 + f) * (ag / d$n_age)
  d$sel_mult_fya <- mult; d$opal_proto <- NULL
  inp$data <- opal:::opal_proto_stamp_data(d, inp$map, inp$parameters)
}
re_name <- intersect(c("rdev_z", "rdev_y"), names(inp$parameters))[1]
bnd <- function(obj, laplace) {
  nm <- names(obj$par); L <- rep(-Inf, length(nm)); U <- rep(Inf, length(nm)); b <- inp$bounds
  if (!is.null(b) && !is.null(b$lower)) for (p in unique(nm)) { ix <- which(nm == p); bx <- which(names(b$lower) == p)
    if (length(bx) == length(ix)) { L[ix] <- b$lower[bx]; U[ix] <- b$upper[bx] } }
  if (laplace) { s <- nm == "log_sigma_r"; L[s] <- log(0.1); U[s] <- log(2) }
  list(lower = L, upper = U)
}
proj_max <- function(g, th, b, tol = 1e-8) { g <- as.numeric(g); g[(th <= b$lower + tol & g > 0) | (th >= b$upper - tol & g < 0)] <- 0; max(abs(g)) }
res <- list(model = model, fit = fit, driver = driver, optset = optset, label = label, options = proto_options_string(),
            cap_min = cap_s / 60, cores = cores, mem_gb = mem_gb, load_start = loads[1],
            lib = basename(lib), lib_sha = tryCatch(as.character(packageDescription("opal")$RemoteSha %||% packageDescription("opal")$Version), error = function(e) NA))
out_file <- file.path(T_DIR, "output", sprintf("fit-%s.rds", label)); dir.create(dirname(out_file), showWarnings = FALSE)
n_fn <- 0L; n_gr <- 0L; capped <- FALSE; best <- list(f = Inf, par = NULL); trace <- list()
mkw <- function(obj, b) list(
  fn = function(p) { if (now() - t_start > cap_s) { capped <<- TRUE; stop("T_CAP") }; f <- obj$fn(p); n_fn <<- n_fn + 1L
    if (is.finite(f) && f < best$f) best <<- list(f = f, par = p); f },
  gr = function(p) { if (now() - t_start > cap_s) { capped <<- TRUE; stop("T_CAP") }; g <- obj$gr(p); n_gr <<- n_gr + 1L
    trace[[length(trace) + 1L]] <<- c(t = now() - t_start, f = if (is.finite(best$f)) best$f else NA, maxg = max(abs(g)), pg = proj_max(g, p, b), load = load1())
    if (n_gr %% 5L == 0L) saveRDS(list(res = res, best = best, trace = do.call(rbind, trace)), out_file); g })
run_nlminb <- function(obj, b, start, scale = NULL, it = it_max) {
  w <- mkw(obj, b)
  tryCatch(nlminb(start, w$fn, w$gr, scale = scale %||% 1, lower = b$lower, upper = b$upper, control = list(iter.max = it, eval.max = 2 * it)),
           error = function(e) list(par = best$par, objective = best$f, iterations = NA_integer_, message = conditionMessage(e), convergence = NA))
}
t0 <- now(); po <- NULL
if (fit == "pen") {
  res$build_s <- system.time(po <- proto_obj(inp))[[3]]; b1 <- bnd(po, FALSE); st <- pmin(pmax(po$par, b1$lower), b1$upper)
  o <- run_nlminb(po, b1, st); th <- o$par; obj <- po; b <- b1
  res$n_random <- 0L
} else {
  se <- NULL; P <- inp$parameters; t_pen <- t_hess <- 0
  if (driver == "fast") {
    po <- proto_obj(inp); b1 <- bnd(po, FALSE); st <- pmin(pmax(po$par, b1$lower), b1$upper)
    o1 <- run_nlminb(po, b1, st); t_pen <- now() - t0; res$pen_objective <- o1$objective; res$pen_iter <- o1$iterations; res$pen_gr_calls <- n_gr
    P <- po$env$parList(o1$par); th1 <- if (is.null(o1$par)) po$par else o1$par
    t1 <- now(); H <- po$he(o1$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE); ev$values <- pmax(ev$values, 1e-8 * max(ev$values))
    V <- ev$vectors %*% (t(ev$vectors) / ev$values); se_pen <- sqrt(diag(V)); t_hess <- now() - t1; res$pen_s <- t_pen; res$hess_s <- t_hess
    pn <- names(po$par); fix_pen <- which(pn != re_name); rm(H, ev, V); invisible(gc())
    res$pen_fn_calls <- n_fn; n_fn <- 0L; n_gr <- 0L; trace <- list(); best <- list(f = Inf, par = NULL)
  }
  inp2 <- inp; inp2$parameters <- P
  # sigma_R is stamped as a constant when `fixed` is on: re-stamp with the Laplace map (D's H1)
  if (!is.null(inp$data$opal_proto)) { M_lap <- inp$map; M_lap$log_sigma_r <- NULL; d0 <- inp$data; d0$opal_proto <- NULL
    inp2$data <- opal:::opal_proto_stamp_data(d0, M_lap, P); res$sigma_r_constant <- "log_sigma_r" %in% names(inp2$data$opal_proto$fixed_values) }
  res$build_s <- system.time(orr <- proto_obj(inp2, random = TRUE, keep_sigma_map = FALSE))[[3]]
  res$n_random <- length(orr$env$random); res$n_fixed <- length(orr$par)
  b <- bnd(orr, TRUE); start <- pmin(pmax(orr$par, b$lower), b$upper); obj <- orr
  scale <- NULL
  if (driver == "fast") { th_n <- names(orr$par); se <- rep(0.1, length(th_n)); m <- match(th_n, pn[fix_pen]); se[!is.na(m)] <- se_pen[fix_pen][m[!is.na(m)]]; scale <- 1 / se }
  t_lap0 <- now()
  o <- run_nlminb(orr, b, start, scale)
  res$lap_iter_first <- o$iterations
  th <- o$par
  if (driver == "fast" && !capped) {   # final gradient check, one restart from the end point
    pg <- proj_max(orr$gr(th), th, b); res$check_pg <- pg
    if (pg > 1e-2) { res$restarted <- TRUE; res$lap_iter_restart <- NA; o2 <- run_nlminb(orr, b, th, scale, it = 100L); if (is.finite(o2$objective) && o2$objective <= o$objective + 1e-8) { res$lap_iter_restart <- o2$iterations; o <- o2; th <- o2$par } }
    else res$restarted <- FALSE
  }
  res$lap_s <- now() - t_lap0
}
res$capped <- capped
if (is.null(th)) th <- best$par
res$total_s <- now() - t_start; res$wall_min <- res$total_s / 60
res$iterations <- sum(res$lap_iter_first, res$lap_iter_restart, na.rm = TRUE) + 0L * 0; if (fit == "pen") res$iterations <- o$iterations; res$convergence <- o$convergence; res$message <- o$message
res$fn_calls <- n_fn; res$gr_calls <- n_gr
res$peak_mem_mb <- hwm_mb()
res$final_objective <- as.numeric(obj$fn(th)); g <- obj$gr(th)
res$max_grad <- max(abs(g)); res$max_grad_projected <- proj_max(g, th, b)
if (fit == "lap") {
  rep <- tryCatch(obj$report(obj$env$last.par.best), error = function(e) NULL)
  if (!is.null(rep)) { res$B0 <- rep$B0; dep <- rep$static_depletion_y %||% (rep$spawning_biomass_y / rep$B0); res$depletion_final <- utils::tail(dep, 1) }
  res$sigma_r <- exp(th[names(th) == "log_sigma_r"])
}
res$load_end <- load1(); res$load_mean <- if (length(trace)) mean(do.call(rbind, trace)[, "load"]) else NA
saveRDS(list(res = res, par = th, trace = do.call(rbind, trace)), out_file)
cat(sprintf("\n=== %s: %.1f min, objective %.6f, proj max grad %.3g, gr calls %d, capped %s, peak %.0f MB\n", label, res$wall_min, res$final_objective, res$max_grad_projected, n_gr, capped, res$peak_mem_mb))
print(t(as.data.frame(res[!vapply(res, function(z) length(z) != 1L, NA)])))
