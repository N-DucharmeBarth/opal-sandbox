# Option 5: per-step tape reuse (RTMB::MakeTape called each step) against the
# vectorised walk and the plain scalar-style loop, at io-yft size (256 steps, 28
# ages, bundled io_yft_data catch). One standalone age-structured model (Pope
# harvest, Beverton-Holt recruitment with deviations as random effects, a
# lognormal index on spawning biomass), so only the population update differs.
#   Rscript --no-init-file option5-tape-reuse.R [form]    form: plain | vec | tape
args <- commandArgs(TRUE); form <- if (length(args)) args[1] else "vec"
.libPaths(c("/home/user/lib-proto", .libPaths()))
suppressPackageStartupMessages({library(RTMB); library(opal); library(Matrix)})
d <- io_yft_data; ny <- d$n_year; na <- d$n_age
cat_y <- apply(d$catch_obs_ysf, 1, sum); cat_y <- cat_y / max(cat_y) * 3e2; nf <- 1   # scaled so the harvest rate stays at a few percent
set.seed(1)
w <- seq(0.5, 60, length.out = na); S <- exp(-0.2 / d$n_season) * rep(1, na)
sel <- plogis((seq_len(na) - 6) / 1.5); mat <- plogis((seq_len(na) - 8) / 1.2)
eps <- 1e-6
pars <- list(logB0 = log(1e6), logsd = log(0.5), dev = rep(0, ny))
pos <- function(x, e = 0.001) ifelse(x >= e, x, e / (2 - x / e))           # smooth posfun-like floor
Sc <- S^(0:(na - 1)); Sc[na] <- Sc[na] / (1 - S[na]); phi <- sum(mat * w * Sc)   # per-recruit spawning biomass at equilibrium
get_N0 <- function(B0) { B0 / phi * Sc }
step_core <- function(N, dev, B0, c_t) {            # one step as a vector function (the plain form of the update)
  Nsum <- sum(N * sel * w) + eps
  Fh <- c_t / Nsum
  h <- Fh * sel
  Nend <- N * (1 - h) * S
  Nnext <- c(0, Nend[1:(na - 1)]); Nnext[na] <- Nnext[na] + Nend[na]
  ssb <- sum(Nnext * mat * w)
  Nnext[1] <- 4 * 0.75 * (B0 / phi) * ssb / (0.25 * B0 + (5 * 0.75 - 1) * ssb + 1e-9) * exp(dev)
  Nnext
}
nll_from <- function(ssb_y, dev, sd) -sum(dnorm(log(ssb_y + 1) - mean(log(ssb_y + 1)), 0, 0.3, log = TRUE)) - sum(dnorm(dev, 0, sd, log = TRUE))
# Vectorised form (the base walk's style): ageing as a fixed shift matrix product, the harvest rate as one
# matrix-vector product; recruitment separately. Same maths as step_core.
Sh <- matrix(0, na, na); for (a in 1:(na - 1)) Sh[a + 1, a] <- 1; Sh[na, na] <- 1
step_vec <- function(N, dev, B0, c_t) {
  .opal_matmul <- opal:::.opal_matmul
  Nsum <- sum(N * sel * w) + eps
  Nend <- N * (1 - c_t / Nsum * sel) * S
  Nnext <- .opal_matmul(Sh, matrix(Nend, ncol = 1))[, 1]
  ssb <- sum(Nnext * mat * w)
  Nnext[1] <- 4 * 0.75 * (B0 / phi) * ssb / (0.25 * B0 + (5 * 0.75 - 1) * ssb + 1e-9) * exp(dev)
  Nnext
}
make_f <- function(form) {
  if (form == "tape") {
    # the step as a tape: inputs c(N, dev, B0), data c_t fixed per call through closure? No: c_t varies by step,
    # so it is an input too (a constant on the outer tape).
    xx <- c(rep(1, na), 0, 1e6, 1e4)
    stp <- MakeTape(function(x) { "c" <- ADoverload("c"); "[<-" <- ADoverload("[<-"); step_core(x[1:na], x[na + 1], x[na + 2], x[na + 3]) }, xx)$atomic()
  }
  function(p) {
    "c" <- ADoverload("c"); "[<-" <- ADoverload("[<-")
    getAll(p); B0 <- exp(logB0); sd <- exp(logsd)
    N <- get_N0(B0) * rep(1, na) * 1  # numbers at start
    ssb <- numeric(ny)
    for (y in seq_len(ny)) {
      ssb[y] <- sum(N * mat * w)
      N <- if (form == "tape") stp(c(N, dev[y], B0, cat_y[y])) else if (form == "vec") step_vec(N, dev[y], B0, cat_y[y]) else step_core(N, dev[y], B0, cat_y[y])
    }
    nll_from(ssb, dev, sd)
  }
}
now <- function() proc.time()[[3]]
tl <- function(obj) { tf <- tempfile(); sink(tf); RTMB::GetTape(obj)$print(); sink(); n <- length(readLines(tf)) - 1; unlink(tf); n }
f <- make_f(form)
t0 <- now(); obj <- MakeADFun(f, pars, random = "dev", silent = TRUE); build <- now() - t0
g1 <- obj$fn(obj$par); t0 <- now(); for (i in 1:2) { obj$fn(obj$par * (1 + 1e-6 * i)); }; fn_s <- (now() - t0) / 2
t0 <- now(); for (i in 1:2) obj$gr(obj$par * (1 + 1e-6 * i)); gr_s <- (now() - t0) / 2
full <- obj$env$last.par.best; rr <- obj$env$random; hh <- numeric(3)
for (i in 1:3) { fl <- full; fl[rr] <- fl[rr] + 1e-6 * i; t1 <- now(); H <- obj$env$spHess(fl, random = TRUE); hh[i] <- now() - t1 }
l <- as.numeric(strsplit(readLines("/proc/loadavg"), " ")[[1]][1])
cat(sprintf("form=%s objective=%.10f build_s=%.2f tape_lines=%d laplace_fn_s=%.3f laplace_gr_s=%.3f inner_hess_first_s=%.3f inner_hess_steady_s=%.3f nnzH=%d load=%.2f\n",
            form, g1, build, tl(obj), fn_s, gr_s, hh[1], median(hh[2:3]), length(as(H, "TsparseMatrix")@x), l))
