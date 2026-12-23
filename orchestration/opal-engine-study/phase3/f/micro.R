.libPaths(c("/home/user/lib-proto", .libPaths()))
suppressMessages({library(opal); library(RTMB)})
d <- io_yft_data; nf <- d$n_fishery; na <- d$n_age
cat("n_fishery", nf, "n_age", na, "n_year", d$n_year, "n_season", d$n_season, "\n")
lines <- function(f, x) { tp <- MakeTape(f, x); tf <- tempfile(); sink(tf); tp$print(); sink(); n <- length(readLines(tf)); unlink(tf); n }
# base: parameter vector x of length na + nf*na (N, sel); counts include the inputs
set.seed(1)
N0 <- exp(rnorm(na)); sel0 <- matrix(runif(nf * na), nf, na)
x0 <- c(N0, sel0)
base <- function(x) { N <- x[1:na]; sel <- RTMB::matrix(x[na + 1:(nf * na)], nf, na); list(N = N, sel = sel) }
cnt <- function(f) lines(f, x0)
n_empty <- cnt(function(x) { b <- base(x); sum(b$N) })
cat("base (sum N):", n_empty, "\n")
ops <- list(
 "exp(-Z)" = function(Z) exp(-Z),
 "g=(1-e)/Z" = function(Z) { e <- exp(-Z); (1 - e) / Z },
 "matmul(A, N) atomic" = NULL)
Z <- function(x) { b <- base(x); b$N * 1.3 + 0.1 }
for (nm in c("exp(-Z)", "g=(1-e)/Z")) cat(nm, ":", cnt(function(x) sum(ops[[nm]](Z(x)))) - cnt(function(x) sum(Z(x))), "\n")
cat("matmul atomic (nf x na) %*% na:", cnt(function(x) { b <- base(x); sum(opal:::.opal_matmul(b$sel, RTMB::matrix(b$N, ncol = 1))[, 1]) }) - n_empty, "\n")
cat("matmul t(sel) %*% F(nf):", cnt(function(x) { b <- base(x); sum(opal:::.opal_matmul(t(b$sel), RTMB::matrix(b$N[1:nf], ncol = 1))[, 1]) }) - n_empty, "\n")
cat("vector mult N*N:", cnt(function(x) { b <- base(x); sum(b$N * b$N) }) - n_empty, "\n")
cat("vector add N+0.1:", cnt(function(x) { b <- base(x); sum(b$N + 0.1) }) - n_empty, "\n")
cat("neg -N:", cnt(function(x) { b <- base(x); sum(-b$N) }) - n_empty, "\n")
cat("sum(N):", cnt(function(x) { b <- base(x); sum(b$N) }) - cnt(function(x) { b <- base(x); b$N[1] }), "\n")
cat("max(sel[f,]) (one fishery):", cnt(function(x) { b <- base(x); max(b$sel[1, ]) }) - cnt(function(x) { b <- base(x); b$sel[1, 1] }), "\n")
cat("sel[f,] slice:", cnt(function(x) { b <- base(x); sum(b$sel[1, ]) }) - cnt(function(x) { b <- base(x); sum(b$sel[1, 1]) }), "\n")
cat("t(sel):", cnt(function(x) { b <- base(x); sum(t(b$sel)) }) - cnt(function(x) { b <- base(x); sum(b$sel) }), "\n")
cat("sel*sel (nf x na):", cnt(function(x) { b <- base(x); sum(b$sel * b$sel) }) - cnt(function(x) { b <- base(x); sum(b$sel) }), "\n")
cat("logspace_add vec nf:", cnt(function(x) { b <- base(x); sum(logspace_add(b$N[1:nf], 0)) }) - cnt(function(x) { b <- base(x); sum(b$N[1:nf]) }), "\n")
