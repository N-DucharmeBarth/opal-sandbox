# How close is the start to the edge? (#267)
suppressPackageStartupMessages({library(opal); library(Matrix)})
case <- commandArgs(TRUE)[[1]]
inputs <- opaka_quickstart_inputs(); map <- inputs$map; parameters <- inputs$parameters
if (case == "vignette") { map$log_sigma_r <- NULL; parameters$rdev_y[] <- 0; random <- "rdev_y"
} else { map$log_sigma_r <- factor(1); random <- c("init_rdev_a", "rdev_y") }
x <- opal_obj(inputs$data, parameters, map, random = random)
data <- opal:::.opal_runtime_data(x$data, x$map, x$parameters)
obj <- RTMB::MakeADFun(opal:::cmb(opal:::opal_model, data), x$parameters, map = x$map,
                       random = x$random, silent = TRUE)
env <- obj$env; r <- env$random; p0 <- env$par
cat("n random", length(r), "n fixed", length(obj$par), "\n")
cat("fixed start:\n"); print(obj$par)
# Joint objective along the first full Newton step from the configured random effects
f0 <- function(u) { p <- p0; p[r] <- u; env$f(p, order = 0) }
g0 <- function(u) { p <- p0; p[r] <- u; env$f(p, order = 1)[r] }
H0 <- function(u) { p <- p0; p[r] <- u; env$spHess(p, random = TRUE) }
u0 <- p0[r]; g <- g0(u0); H <- H0(u0)
ev <- eigen(as.matrix(H), symmetric = TRUE, only.values = TRUE)$values
cat("start: joint f", f0(u0), "max|g|", max(abs(g)), "Hessian eig range", range(ev), "\n")
step <- -solve(H, g)
cat("full Newton step: max|step|", max(abs(step)), "\n")
for (t in c(1, 0.5, 0.25, 0.1, 0.05, 0.02, 0.01)) cat(sprintf(" t=%5.2f joint f=%.6g\n", t, f0(u0 + t * step)))
# Inner optimum at the start
fv <- obj$fn(obj$par); uh <- env$last.par.best[r]; Hh <- H0(uh)
evh <- eigen(as.matrix(Hh), symmetric = TRUE, only.values = TRUE)$values
cat("inner optimum: fn", fv, "max|u|", max(abs(uh)), "Hessian eig range", range(evh),
    "cond", max(evh) / min(evh), "\n")
cat("joint f along u_hat * s (distance from the inner optimum towards 0 and beyond):\n")
for (s in c(0, 0.5, 1, 1.5, 2, 3, 5)) cat(sprintf(" s=%3.1f f=%.6g\n", s, f0(s * uh)))
# Sensitivity of the Laplace start evaluation to tiny perturbations of the fixed start
set.seed(1)
for (eps in c(1e-14, 1e-10, 1e-6, 1e-3, 1e-2, 5e-2, 1e-1)) {
  out <- replicate(3, {
    env$last.par.best <- p0; env$value.best <- Inf
    pp <- obj$par * (1 + eps * rnorm(length(obj$par))) + eps * rnorm(length(obj$par))
    v <- obj$fn(pp); gg <- obj$gr(pp); c(v, all(is.finite(gg)))
  })
  cat(sprintf("eps=%g fn: %s gr finite: %s\n", eps, paste(signif(out[1, ], 10), collapse = " "),
              paste(as.logical(out[2, ]), collapse = " ")))
}
