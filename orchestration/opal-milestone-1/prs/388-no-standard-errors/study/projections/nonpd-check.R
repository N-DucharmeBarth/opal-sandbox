# Hessians that are not positive definite, and the Opal-object path with a bound.
source("projections-check-common.R")  # run from this folder
d <- inp$data
rep0 <- base$report(free$par)
nit <- 200L
sel <- array(0, c(nit, d$n_fishery, 5, d$n_age))
for (y in 1:5) for (f in seq_len(d$n_fishery)) sel[, f, y, ] <- rep(rep0$sel_fya[f, d$n_year, ], each = nit)
catch <- array(rep(d$catch_obs_ysf[d$n_year, , ], each = 5), c(5, d$n_season, d$n_fishery))
try_case <- function(label, obj, par) {
  obj$fn(par); H <- obj$he(par); ev <- eigen((H + t(H)) / 2, only.values = TRUE)$values
  cat(sprintf("\n== %s: smallest eigenvalue %.3g, negative %d, opal .opal_hessian_pd %s, max|gr| %.2g\n",
      label, min(ev), sum(ev < 0), opal:::.opal_hessian_pd(H)$positive, max(abs(obj$gr(par)))))
  obj$fn(par); w <- character()
  p <- tryCatch(withCallingHandlers({ set.seed(1); capture.output(p <- project_dynamics(d, obj,
        n_proj = 5L, n_iter = nit, rdev_y = matrix(0, nit, 5), sel_fya = sel, catch_ysf = catch)); p },
      warning = function(m) { w <<- c(w, conditionMessage(m)); invokeRestart("muffleWarning") }),
    error = function(e) e)
  if (inherits(p, "error")) cat("project_dynamics: error:", conditionMessage(p), "\n") else {
    sb <- vapply(p, function(z) z$spawning_biomass_y[6], 0)
    cat(sprintf("project_dynamics: returns; year 5 median %.0f, 90%% %.0f-%.0f, non-finite %d of %d\n",
        median(sb, na.rm = TRUE), quantile(sb, .05, na.rm = TRUE), quantile(sb, .95, na.rm = TRUE),
        sum(!is.finite(sb)), nit))
  }
  cat("  warnings:", length(w), unique(w), "\n")
  obj$fn(par); w <- character()
  x <- tryCatch(withCallingHandlers(get_cor_pairs(obj),
      warning = function(m) { w <<- c(w, conditionMessage(m)); invokeRestart("muffleWarning") }),
    error = function(e) paste("error:", conditionMessage(e)))
  if (is.data.frame(x)) { cat("get_cor_pairs:\n"); print(x, row.names = FALSE) } else cat("get_cor_pairs:", x, "\n")
  cat("  warnings:", length(w), unique(w), "\n")
}
# 1. singular: the fitted model's Hessian with one row and column set to 0 (a
# parameter without information), supplied through obj$he
o <- base; o$he <- function(...) { H <- base$he(free$par); H[2, ] <- 0; H[, 2] <- 0; H }
try_case("one parameter without information (singular, constructed)", o, free$par)
# 2. indefinite: a point that is not a minimum (a fit stopped early, or a wrong start)
o <- build(); set.seed(3); found <- FALSE
for (s in c(0.1, 0.3, 0.6, 1, 2)) for (k in 1:20) {
  if (found) break
  q <- free$par + rnorm(length(free$par), 0, s); h <- tryCatch(o$he(q), error = function(e) NULL)
  if (!is.null(h) && all(is.finite(h)) && is.finite(o$fn(q)) && min(eigen(h, only.values = TRUE)$values) < -1e-3) {
    found <- TRUE; try_case(sprintf("a point off the optimum (sd %.1f): indefinite", s), o, q)
  }
}
# 4. the Opal-object path with a bound: anything said?
p0 <- base$env$parList(free$par)[names(inp$parameters)]; p0$log_B0 <- free$par[[1]] - 0.068
x <- suppressMessages(opal_obj(d, p0, inp$map))
bb <- get_bounds(base, inp$parameters); up <- bb$upper; up[1] <- free$par[1] - 0.068
said <- character()
h <- function(expr) withCallingHandlers(expr,
  warning = function(m) { said <<- c(said, paste("warning:", class(m)[1], conditionMessage(m))); invokeRestart("muffleWarning") },
  message = function(m) { said <<- c(said, paste("message:", conditionMessage(m))); invokeRestart("muffleMessage") })
x <- opal_update(x, bounds = list(lower = bb$lower, upper = up))
x <- h(opal_fit(x, newton_steps = 5L))
cat("\n== opal_fit with log_B0 bounded; said:\n"); print(substr(said, 1, 300)); said <- character()
m <- x$validation$fit$metrics
cat("passes:", x$validation$fit$passes, " objective", x$fit$opt$objective, "\n")
cat("max gradient", m$max_gradient, " positive Hessian", m$positive_hessian, "\n")
cat("log_B0 - bound:", x$fit$opt$par[[1]] - up[[1]], " bound stored:", x$bounds$upper[[1]], "\n")
str(m[c("convergence","max_gradient_kkt","positive_hessian","inside_bounds","valid_population","hessian_error")]); str(m$biology$passes); print(x$validation$fit$passes); print(x$validation$fit$error); print(x$fit$opt$message)
invisible(utils::capture.output(x <- h(opal_project(x, uncertainty = "mvn", name = "p", seed = 1, n_proj = 5L, n_iter = 20L,
  rdev_y = matrix(0, 20, 5), sel_fya = sel[1:20, , , ], catch_ysf = catch))))
cat("== opal_project said:", length(said), "\n"); print(substr(said, 1, 300))
