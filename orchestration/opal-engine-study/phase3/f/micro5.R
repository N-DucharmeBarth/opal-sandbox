# one step of plain (B) and lean Baranov on a fake ctx: values and tape lines. Args: <lib>
args <- commandArgs(TRUE); .libPaths(c(args[1], .libPaths()))
suppressMessages({library(opal); library(RTMB)})
ns <- asNamespace("opal")
d <- io_yft_data; nf <- d$n_fishery; na <- d$n_age
lines <- function(f, x) { tp <- MakeTape(f, x); tf <- tempfile(); sink(tf); tp$print(); sink(); n <- length(readLines(tf)); unlink(tf); n }
set.seed(2)
sel0 <- matrix(runif(nf * na), nf, na); N0 <- 1e3 * exp(rnorm(na)) * exp(-(1:na) / 8); M0 <- rep(0.3, na)
w0 <- seq(1, 40, length.out = na)
units <- d$catch_units_f
Cdat <- numeric(nf); Cdat[c(1, 2, 5, 8)] <- c(50, 20, 80, 10) * ifelse(units[c(1, 2, 5, 8)] == 1, 1, 0.1)
mk_ctx <- function(lean, per_step = FALSE, units = d$catch_units_f) {
  ctx <- new.env(); ctx$n_fishery <- nf; ctx$n_age <- na; ctx$n_season <- 1L
  cs <- array(0, c(1, 1, nf)); cs[1, 1, ] <- Cdat; ctx$catch_obs_ysf <- cs
  ctx$catch_units_f <- units; ctx$weight_fya <- array(rep(w0, each = nf), c(nf, 1, na)); ctx$eps_denom <- 1e-6
  ctx$sel_time_invariant <- !per_step; ctx$need_fy <- matrix(TRUE, nf, 1); ctx$lean <- lean
  ctx$proto <- list(catch = "baranov_lean", dyn = "ops"); ctx$M_a <- M0; ctx
}
run <- function(fun, per_step = FALSE, units = d$catch_units_f, nsteps = 1) { ctx <- mk_ctx(TRUE, per_step, units); function(x) {
  N <- x[1:na]; sel <- RTMB::matrix(x[na + 1:(nf * na)], nf, na)
  out <- 0
  for (i in 1:nsteps) { r <- fun(ctx, N, 1L, 1L, sel, NULL); out <- out + sum(r$n_end_a) + sum(r$catch_fa) + r$penalty }
  out
} }
fn <- list(plain = ns$.opal_proto_catch_baranov, lean = ns$.opal_proto_catch_baranov_lean)
x0 <- c(N0, sel0)
for (ps in c(FALSE, TRUE)) for (un in list(d$catch_units_f, rep(1, nf), rep(c(1, 2), nf / 2), rep(c(2, 1), nf / 2))) {
  v <- sapply(fn, function(f) { tp <- MakeTape(run(f, ps, un, 1), x0); tp(x0) })
  l2 <- sapply(fn, function(f) lines(run(f, ps, un, 2), x0)); l1 <- sapply(fn, function(f) lines(run(f, ps, un, 1), x0))
  g <- lapply(fn, function(f) { tp <- MakeTape(run(f, ps, un, 1), x0); tp$jacfun()(x0) })
  cat(sprintf("per_step=%s units=%s: value rel diff %.2e, grad rel %.2e | lines first step plain %d lean %d; extra step plain %d lean %d\\n", ps,
    paste(unique(un), collapse = "/"), abs(v[2] - v[1]) / abs(v[1]), max(abs(g$lean - g$plain)) / max(abs(g$plain)), l1[1], l1[2], l2[1] - l1[1], l2[2] - l1[2]))
}
