# Claim 11: (a) algebra: Dirichlet-multinomial and multinomial log pmf with the zero-count cells dropped, against
# RTMBdist::ddirmult / stats::dmultinom, including predictions that do not sum to one; (b) the patch on opal 361e3e9
# (R_REVIEW_LIB=/home/user/rlibzc) on the io-yft DM model: objective, gradient and tape with the option off/on.
source("00-common.R")   # run with R_REVIEW_LIB=/home/user/rlibzc
stopifnot(exists(".opal_skip_zero_cells", asNamespace("opal")))
set.seed(1); worst <- c(dm = 0, mn = 0)
dm_skip <- function(x, a) { nz <- x > 0; A <- sum(a); n <- sum(x)
  lgamma(n + 1) - sum(lgamma(x[nz] + 1)) + lgamma(A) - lgamma(n + A) + sum(lgamma(x[nz] + a[nz]) - lgamma(a[nz])) }
for (i in 1:2000) { k <- sample(5:40, 1); p <- rgamma(k, 0.3); p <- p / sum(p); x <- as.vector(rmultinom(1, sample(1:300, 1), p))
  x[sample(k, sample(0:(k - 2), 1))] <- 0; if (sum(x) == 0) next; tau <- exp(runif(1, -3, 5))
  worst["dm"] <- max(worst["dm"], abs(dm_skip(x, p * tau) - RTMBdist::ddirmult(x, sum(x), p * tau, log = TRUE)))
  worst["mn"] <- max(worst["mn"], abs(lgamma(sum(x) + 1) - sum(lgamma(x[x > 0] + 1)) + sum(x[x > 0] * log(p[x > 0])) - dmultinom(x, prob = p, log = TRUE))) }
cat(sprintf("2000 random rows: max |skip - full| DM %.2e, multinomial %.2e\n", worst["dm"], worst["mn"]))
# predictions that do not sum to one: the patch uses A = exp(log_tau), the full density A = exp(log_tau) * sum(pred)
x <- c(5, 0, 3, 0, 0, 2); p <- c(.3, .2, .2, .1, .1, .1) * 1.01; tau <- 20
cat(sprintf("pred summing to 1.01: patch-style (A = tau) %.6f vs full (A = tau * sum p) %.6f\n",
  { nz <- x > 0; a <- p * tau; lgamma(11) - sum(lgamma(x[nz] + 1)) + lgamma(tau) - lgamma(10 + tau) + sum(lgamma(x[nz] + a[nz]) - lgamma(a[nz])) },
  RTMBdist::ddirmult(x, 10, p * tau, log = TRUE)))
# (b) io-yft DM model of the run
m <- io_pen(); res <- list()
for (on in c(FALSE, TRUE)) { options(opal.skip_zero_cells = on)
  obj <- RTMB::MakeADFun(func = cmb(opal_model, m$data), parameters = m$parameters, map = m$map, silent = TRUE)
  set.seed(2); pp <- obj$par + rnorm(length(obj$par), 0, 0.02)
  tg <- median(sapply(1:15, function(i) system.time(obj$gr(pp))[[3]]))
  res[[as.character(on)]] <- list(f = obj$fn(obj$par), fp = obj$fn(pp), g = as.vector(obj$gr(pp)), tape = .Call(get("InfoADFunObject", asNamespace("RTMB")), obj$env$ADFun$ptr)$opstack_size, tg = tg) }
a <- res[["FALSE"]]; b <- res[["TRUE"]]
cat(sprintf("io-yft DM: objective at optimum %.10f vs %.10f (rel %.1e); perturbed rel %.1e; gradient max rel %.1e; tape %d -> %d (%+.1f%%); gradient %.0f -> %.0f ms\n",
  a$f, b$f, abs(a$f - b$f) / a$f, abs(a$fp - b$fp) / abs(a$fp), max(abs(a$g - b$g)) / max(abs(a$g)), a$tape, b$tape, 100 * (b$tape / a$tape - 1), 1000 * a$tg, 1000 * b$tg))
