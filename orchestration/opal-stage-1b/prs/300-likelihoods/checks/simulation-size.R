# Q2, option D: in the simulation branch, n is rounded up or down at random with its fraction
# as the probability, `floor(n + runif(1))`. The fitting branch uses the fractional data.
source("common.R")
theta <- 5
n <- c(2.4, 2.4, 0.3)            # multinomial, Dirichlet-multinomial, multinomial
kind <- c("multinomial", "dm", "multinomial")
y <- c(1.2, 0.8, 0.4, 1.2, 0.8, 0.4, 0.2, 0.1, 0)
objective <- function(par) {
  u <- par$u
  nll <- -sum(dnorm(u, 0, exp(par$log_sd), log = TRUE))
  y <- OBS(y)
  for (i in 1:3) {
    p <- exp(c(par$b + u, 0, -0.5))
    p <- p / sum(p)
    x <- y[3 * (i - 1) + 1:3]
    if (inherits(x, "simref")) {
      size <- floor(n[i] + runif(1))
      if (kind[i] == "dm") RTMBdist::ddirmult(x, size, theta * p, log = TRUE) else
        RTMB::dmultinom(x, size, p, log = TRUE)
    } else {
      constant <- lgamma(n[i] + 1) - sum(lgamma(x + 1))
      nll <- nll - constant - if (kind[i] == "dm") {
        lgamma(theta) - lgamma(n[i] + theta) + sum(lgamma(x + theta * p) - lgamma(theta * p))
      } else sum(x * log(p))
    }
  }
  nll
}
start <- list(b = 0.2, log_sd = log(0.5), u = 0)
build <- function(random) MakeADFun(objective, start, random = random, silent = TRUE)

# The fit draws nothing and does not change.
set.seed(1)
seed <- .Random.seed
obj <- build("u")
before <- c(obj$fn(obj$par), obj$gr(obj$par))
cat("fit leaves the random number state alone:", identical(seed, .Random.seed), "\n")
for (i in 1:50) obj$simulate()
after <- c(obj$fn(obj$par), obj$gr(obj$par))
again <- build("u")
cat("value and gradient after 50 simulations:", identical(before, after),
    "; of a new build:", identical(before, c(again$fn(again$par), again$gr(again$par))), "\n")
draw <- function() {
  set.seed(7)
  replicate(20, obj$simulate()$y)
}
one <- draw()
two <- draw()
cat("same seed, same data:", identical(one, two), "\n")
# RTMB looks for the marked vector by its name (here `y`) in every calling function, and so
# evaluates an argument of that name that was not used yet: here one that draws a number.
caller <- function(value, y) value
other <- function(value, z) value
cat("the same inside a call with an unused argument `z`:",
    identical(one, other(draw(), runif(1))), "; `y`:", identical(one, caller(draw(), runif(1))),
    "\n")

# Frequencies, with u held at 0, against the exact mixture of the two sizes.
obj <- MakeADFun(objective, start, map = list(u = factor(NA)), silent = TRUE)
draws <- 40000
set.seed(2)
Y <- t(replicate(draws, obj$simulate()$y))
p <- exp(c(0.2, 0, -0.5))
p <- p / sum(p)
all <- as.matrix(expand.grid(0:3, 0:3, 0:3))
for (i in 1:3) {
  low <- floor(n[i])
  up <- n[i] - low
  outcomes <- all[rowSums(all) %in% c(low, low + 1), , drop = FALSE]
  exact <- apply(outcomes, 1, function(x) {
    size <- sum(x)
    d <- if (size == 0) 1 else if (kind[i] == "dm") RTMBdist::ddirmult(x, size, theta * p) else
      dmultinom(x, prob = p)
    d * if (size == low) 1 - up else up
  })
  x <- Y[, 3 * (i - 1) + 1:3]
  found <- table(factor(apply(x, 1, paste, collapse = " "),
                        apply(outcomes, 1, paste, collapse = " ")))
  test <- chisq.test(as.vector(found), p = exact)
  cat(sprintf("%-11s n = %g: exact probabilities sum to %.6f; %d outcomes, chi-square p = %.2f; ",
              kind[i], n[i], sum(exact), nrow(outcomes), test$p.value),
      "largest difference ", signif(max(abs(found / draws - exact)), 2),
      "; mean size ", mean(rowSums(x)), "; sizes ", paste(sort(unique(rowSums(x))), collapse = ", "),
      "\n", sep = "")
}
