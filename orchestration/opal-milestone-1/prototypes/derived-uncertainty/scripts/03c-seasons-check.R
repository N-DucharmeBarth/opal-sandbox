# Task 3 (cont.): does msy_yield() match opal's plain-R equilibrium with several seasons?
args <- commandArgs(FALSE); src <- sub("--file=", "", args[grep("--file=", args)])
source(file.path(dirname(src), "common.R")); use_lib("local")
set.seed(1); n <- 12; nf <- 3; seasons <- 4L
sel <- matrix(plogis(outer(1:nf, 1:n, function(f, a) (a - 2 - f) * 0.8)), nf, n); w <- matrix(runif(nf * n, .5, 2), nf, n) * rep(1 + 0.3 * (1:n), each = nf)
fw <- c(.5, .3, .2); M <- rep(.25, n); sp <- c(0, 0, pmin(1, 0.2 * (3:n - 2))) * 3
B0 <- 1000; ui <- opal:::get_unfished_init(B0, 0.75, M, sp)
rest <- c(colSums(fw * sel), colSums(fw * sel * w), M, sp, ui$alpha, ui$beta)
tp <- opal:::msy_derivative_tapes(c(0.1, rest), n, seasons)
eq <- function(u) opal:::.opal_equilibrium(u, fw, sel, w, M, sp, ui$alpha, ui$beta, seasons)
cat("yield  plain vs tape:", sapply(c(.05, .15, .3), function(u) c(eq(u)$yield, opal:::msy_yield(c(u, rest), n, seasons)[1])), "\n")
o <- optimise(function(u) -eq(u)$yield, c(0, 1), tol = 1e-10)$minimum
cat("u_msy grid/optimise:", o, " newton(6 steps from 0.05):", opal:::msy_newton(rest, n, seasons, 0.05, 6, "ad", tp), "\n")
