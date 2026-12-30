# Searches on invented relations, 100af763 (head/) against 5009f5d4 (installed). b is a vector: each deviation asks for clip(c + d v + s (used - c)),
# or jumps (a deviation on and off its bound: 0 when used > .5, 1 when used <= .5, no fixed point).
suppressMessages(library(opal)); ns <- asNamespace("opal"); new <- ns$.opal_sigma_search; e <- new.env(parent = ns); sys.source("fix/R/tune-sigma-r.R", e); old <- e$.opal_sigma_search
set.seed(as.integer(commandArgs(TRUE)[1])); N <- as.integer(commandArgs(TRUE)[2]); lim <- log(c(.05, 3)); out <- list()
for (i in 1:N) { n <- sample(c(30, 60, 100), 1); a <- runif(4, -.4, .4); m <- runif(4, -3.2, 1.3); w <- runif(4, .4, 1.5); l <- -exp(runif(1, log(.02), log(60))); z <- runif(1, -3, 1)
  f <- function(v) l * (v - z) + sum(a * exp(-((v - m) / w)^2)); kind <- sample(c("shrinks", "round", "jump"), 1); k <- 5
  s <- if (kind == "shrinks") runif(k, -.6, .6) else c(runif(1, -3, -1.02), runif(k - 1, -.6, .6)); cc <- runif(k, .02, .98); d <- runif(k, -.3, .3); g <- runif(k, -.1, .1)
  ask <- function(u, v) { x <- pmin(pmax(cc + d * v + s * (u - cc - d * v), 0), 1); if (kind == "jump") x[1] <- if (u[1] > .5) 0 else 1; x }
  fixed <- function(v) pmin(pmax(cc + d * v, 0), 1); true <- function(v) f(v) + sum(g * fixed(v))   # the fixed point of each clipped line
  low <- 0; ev <- function(v, state, share = 1) { u <- if (is.null(state$used)) state$asked else state$used + share * (state$asked - state$used); q <- ask(u, v); low <<- min(low, 0)
    list(change = max(f(v) + sum(g * u), log(.5)), b_change = max(abs(q - u)), n = n, state = list(used = u, asked = q)) }
  st <- log(runif(1, .1, 1.5)); s0 <- list(asked = runif(k)); r <- new(ev, st, s0, lim, 1e-3, 40); o <- old(ev, st, s0, lim, 1e-3, 40)
  # error in log(sigma_r) of a settled answer: distance to the nearest zero of the true relation
  err <- NA; if (r$outcome == "settled" && kind != "jump") { x <- r$value + seq(-.1, .1, length = 801); y <- vapply(x, true, 0); j <- which(y[-801] > 0 & y[-1] <= 0); err <- if (length(j)) min(abs(x[j] - r$value)) else Inf }
  out[[i]] <- data.frame(kind, new = r$outcome, old = o$outcome, same = identical(r$path, o$path) && identical(r$probe, o$probe) && r$n_refits == o$n_refits, err, last_b = tail(r$path$b_change, 1), nn = r$n_refits, no = o$n_refits,
    gap = if (r$outcome == "settled") max(abs(r$state$asked - r$state$used)) else NA) }
d <- do.call(rbind, out); for (k in unique(d$kind)) { u <- d[d$kind == k, ]; cat("\n==", k, nrow(u), " same path", sum(u$same), "\n"); print(table(old = u$old, new = u$new)) }
x <- d[d$new == "settled", ]; cat("settled", nrow(x), "largest b used against asked", max(x$gap), "; error in log sigma_r above .0015:", sum(x$err > .0015), "above .003:", sum(x$err > .003), "\n"); print(head(x[order(-x$err), ], 6))
y <- d[d$kind == "shrinks" & !d$same, ]; cat("shrinks but another path:", nrow(y), "\n"); print(table(y$old, y$new)); print(summary(y$nn - y$no)); y <- d[d$old == "settled" & d$new != "settled", ]; cat("old settled, new not:", nrow(y), "\n"); print(y)
