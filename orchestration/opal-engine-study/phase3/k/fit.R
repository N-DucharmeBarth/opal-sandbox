# Fit harness (contract §4): the study's Laplace driver.
#   Rscript --no-init-file fit.R <lib> <model> <label> [option=value ...]
# 1. penalised fit (deviations fixed effects, sigma_R as the model's map), nlminb with the model's bounds;
# 2. Laplace (rdev_y / rdev_z random, sigma_R free in [log 0.1, log 2] unless K_SIGMA=map), warm start from 1,
#    nlminb(scale = 1/SE) with SE from the penalised joint Hessian (eigenvalue floor 1e-8 max), exact bounds;
# 3. final gradient, one Newton polish (finite-difference Hessian of the Laplace gradient), pdHess (sdreport).
# Writes output/fit-<model>-<label>.rds and appends a row to output/fit.csv. K_ITER caps nlminb iterations (default 300).
args <- commandArgs(TRUE)
lib <- args[1]; model <- args[2]; label <- args[3]
.libPaths(c(lib, .libPaths()))
for (a in args[-(1:3)]) {
  kv <- strsplit(a, "=", fixed = TRUE)[[1]]
  v <- if (kv[2] %in% c("TRUE", "FALSE")) as.logical(kv[2]) else kv[2]
  do.call(options, stats::setNames(list(v), paste0("opal.proto.", kv[1])))
}
source("/home/user/opal-sandbox/orchestration/opal-engine-study/phase3/k/models.R")
now <- function() proc.time()[[3]]
load1 <- function() as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
compress <- proto_compress(); it_max <- as.integer(Sys.getenv("K_ITER", "300"))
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
res <- list(model = model, label = label, options = proto_options_string(), compress = compress, load_start = load1())
# 1. penalised
t0 <- now(); po <- proto_obj(inp); b1 <- bnd(po, FALSE)
o1 <- nlminb(po$par, po$fn, po$gr, lower = b1$lower, upper = b1$upper, control = list(iter.max = it_max, eval.max = 2 * it_max))
res$pen_s <- now() - t0; res$pen_objective <- o1$objective; res$pen_iter <- o1$iterations; res$pen_msg <- o1$message
P <- po$env$parList(o1$par)
H <- po$he(o1$par); H <- (H + t(H)) / 2; ev <- eigen(H, symmetric = TRUE)
ev$values <- pmax(ev$values, 1e-8 * max(ev$values)); V <- ev$vectors %*% (t(ev$vectors) / ev$values); se_pen <- sqrt(diag(V))
# 2. Laplace
inp2 <- inp; inp2$parameters <- P
orr <- proto_obj(inp2, random = TRUE, keep_sigma_map = Sys.getenv("K_SIGMA", "free") == "map")
th <- names(orr$par); pn <- names(po$par); se <- rep(0.1, length(th))
fix_pen <- which(pn != re_name); ix <- which(th != "log_sigma_r" | !("log_sigma_r" %in% pn[fix_pen]))
m <- match(th, pn[fix_pen]); se[!is.na(m)] <- se_pen[fix_pen][m[!is.na(m)]]
b2 <- bnd(orr, TRUE); start <- pmin(pmax(orr$par, b2$lower), b2$upper)
t0 <- now()
o2 <- nlminb(start, orr$fn, orr$gr, scale = 1 / se, lower = b2$lower, upper = b2$upper, control = list(iter.max = it_max, eval.max = 2 * it_max))
res$lap_s <- now() - t0; res$lap_objective <- o2$objective; res$lap_iter <- o2$iterations; res$lap_msg <- o2$message
g <- as.numeric(orr$gr(o2$par)); res$lap_maxgrad <- max(abs(g))
# 3. Newton polish (one step, finite-difference Hessian of the gradient), then gradient and pdHess
Hl <- optimHess(o2$par, orr$fn, orr$gr); step <- tryCatch(solve(Hl, g), error = function(e) rep(0, length(g)))
par_pol <- pmin(pmax(o2$par - step, b2$lower), b2$upper); f_pol <- orr$fn(par_pol)
if (is.finite(f_pol) && f_pol <= o2$objective + 1e-8) { res$polish_accepted <- TRUE; par_fin <- par_pol } else { res$polish_accepted <- FALSE; par_fin <- o2$par }
gf <- as.numeric(orr$gr(par_fin)); res$final_objective <- orr$fn(par_fin); res$final_maxgrad <- max(abs(gf))
sd <- tryCatch(RTMB::sdreport(orr, par.fixed = par_fin), error = function(e) NULL)
res$pdHess <- if (is.null(sd)) NA else sd$pdHess
rep <- orr$report(orr$env$last.par.best)
res$B0 <- rep$B0; dep <- rep$static_depletion_y %||% (rep$spawning_biomass_y / rep$B0); res$depletion_final <- utils::tail(dep, 1)
res$converged <- isTRUE(res$final_maxgrad < 1e-3) && isTRUE(res$pdHess)
res$load_end <- load1()
saveRDS(list(res = res, par = par_fin, opt = o2, pen = o1), file.path(K_DIR, "output", sprintf("fit-%s-%s.rds", model, label)))
row <- as.data.frame(res); print(t(row))
f <- file.path(K_DIR, "output", "fit.csv")
old <- if (file.exists(f)) utils::read.csv(f) else NULL
utils::write.csv(if (is.null(old)) row else merge(old, row, all = TRUE, sort = FALSE), f, row.names = FALSE)
