# Review of S8's repair (24648b86): Dirichlet residuals and the second calculation at 0.6 of the
# scale, against integration over the random effect. OPALDIR: a checkout of opal.
# Rscript --no-init-file dirichlet-second-scale.R <aimed|harsh|far|ordinary|bins>; stored <part>:
# the summary of a stored run, with its exact values calculated again
opal <- Sys.getenv("OPALDIR", "/home/user/opal-review300d")
suppressMessages(pkgload::load_all(opal, quiet = TRUE, helpers = FALSE))
library(testthat)
test <- readLines(file.path(opal, "tests/testthat/test-engine-predict.R"))
eval(parse(text = test[seq_len(grep("^expect_predicted <- ", test) - 1L)]))
part <- commandArgs(TRUE)[1L]
total <- function(v) {
  v[is.na(v)] <- -Inf
  if (max(v) == -Inf) return(-Inf)
  max(v) + log(sum(exp(v - max(v))))
}
grid <- seq(-60, 60, length.out = 60001)
# Exact residuals of all bins, each given those before.
exact <- function(x, theta, sd, eta, every = TRUE) {
  K <- length(x)
  u <- if (sd < 1e-3) 0 else grid * sd
  p <- outer(seq_len(K), u, function(j, u) eta[j] + u * j / K)
  p <- exp(p - rep(apply(p, 2, max), each = K))
  p <- t(p) / colSums(p)
  w <- if (sd < 1e-3) 0 else dnorm(u, 0, sd, log = TRUE)
  z <- rep(NA_real_, K - 1L)
  for (j in seq_len(if (every) K - 1L else 1L)) {
    # The rest's share too: that of the bin is 1 in double precision for a logit above 37.
    s <- x[j] / sum(x[j:K])
    left <- sum(x[(j + 1L):K]) / sum(x[j:K])
    high <- s > 0.5
    a <- theta * p[, j]
    b <- theta * rowSums(p[, (j + 1L):K, drop = FALSE])
    w <- w - total(w)
    lower <- total(w + if (high) pbeta(left, b, a, lower.tail = FALSE, log.p = TRUE) else
      pbeta(s, a, b, log.p = TRUE))
    upper <- total(w + if (high) pbeta(left, b, a, log.p = TRUE) else
      pbeta(s, a, b, lower.tail = FALSE, log.p = TRUE))
    if (is.finite(lower) || is.finite(upper)) {
      z[j] <- if (lower < upper) qnorm(lower, log.p = TRUE) else -qnorm(upper, log.p = TRUE)
    }
    w <- w + if (high) dbeta(left, b, a, log = TRUE) else dbeta(s, a, b, log = TRUE)
  }
  z
}
# What opal shows, and what its first calculation alone gives.
runs <- get(".opal_predict_runs", asNamespace("opal"))
shown <- function(x, theta, sd, eta) {
  m <- predict_model(rbind(x), "dirichlet", theta, sd, eta)
  calls <- list()
  q <- with_mocked_bindings(suppressWarnings(predict_ends(m)), .opal_predict_runs = function(...) {
    out <- runs(...)
    calls[[length(calls) + 1L]] <<- out
    out
  }, .package = "opal")
  first <- calls[[1L]]
  data.frame(first = ifelse(first$reason == "", opal:::.opal_tail_residual(as.matrix(first[1:3]), 0.5), NA),
             shown = q$z, blank = q$reason != "", twice = length(calls) > 1L)
}
r <- NULL
failed <- 0
add <- function(x, theta, sd, eta, every = FALSE) {
  if (any(!is.finite(x)) || any(x < 1e-250)) return(invisible())
  q <- try(shown(x, theta, sd, eta), silent = TRUE)
  if (inherits(q, "try-error")) {
    failed <<- failed + 1
    cat("ERROR", theta, sd, x, q)
    return(invisible())
  }
  z <- exact(x, theta, sd, eta, every)
  p <- exp(eta) / sum(exp(eta))
  for (j in seq_len(if (every) length(z) else 1L)) {
    r <<- rbind(r, data.frame(bin = j, theta, p = p[j], sd, logit = log(x[j] / sum(x[-seq_len(j)])),
                              exact = z[j], q[j, ]))
  }
}
started <- proc.time()[3]
go <- function(limit = 840) proc.time()[3] - started < limit
if (part == "aimed") {                       # the 674 of the last check
  set.seed(77)
  for (i in 1:674) if (go()) {
    theta <- 10^runif(1, 2.5, 8); sd <- sample(c(0.5, 1, 1.5, 2, 3), 1); p <- plogis(runif(1, -5, 2))
    logit <- qlogis(p) - runif(1, 5, 18) * sd
    add(c(plogis(logit), plogis(-logit)), theta, sd, log(c(p, 1 - p)))
  }
}
if (part == "harsh") {                       # the 596: first bin of three
  set.seed(5)
  for (i in 1:600) if (go()) {
    theta <- 10^runif(1, 1, 8); sd <- sample(c(0.05, 0.2, 0.5, 1, 2), 1); p <- plogis(runif(1, -5, 2))
    z <- sample(c(-1, 1), 1) * runif(1, 6, 34)
    logit <- qlogis(p) + z * sqrt(1 / (theta * p) + 1 / (theta * (1 - p)) + (sd / 2)^2 * sample(c(0, 1, 0.3), 1))
    add(c(plogis(logit), plogis(-logit) * c(0.55, 0.45)), theta, sd, log(c(p, (1 - p) * c(0.6, 0.4))))
  }
}
if (part == "far") {                         # both sides, stronger effects, theta to 1e9
  set.seed(91)
  for (i in 1:1500) if (go(600)) {
    theta <- 10^runif(1, 3, 9); sd <- sample(c(1, 2, 3, 4, 6, 10), 1); p <- plogis(runif(1, -9, 4))
    logit <- qlogis(p) + sample(c(-1, 1), 1) * exp(runif(1, log(4), log(40))) * sd / 2
    add(c(plogis(logit), plogis(-logit)), theta, sd, log(c(p, 1 - p)))
  }
}
if (part == "ordinary") {                    # simulated; random effects weak to strong
  set.seed(92)
  for (i in 1:700) if (go(420)) {
    theta <- 10^runif(1, 0.3, 8); sd <- sample(c(0.05, 0.3, 1, 2, 4, 6), 1); p <- plogis(runif(1, -6, 2))
    eta <- log(c(p, (1 - p) * c(0.6, 0.4)))
    e <- exp(eta + rnorm(1) * sd * (1:3) / 3); e <- e / sum(e)
    logit <- log(rgamma(1, theta * e[1])) - log(rgamma(1, theta * (1 - e[1])))
    add(c(plogis(logit), plogis(-logit) * c(0.55, 0.45)), theta, sd, eta)
  }
}
if (part == "bins") {                        # 3 to 7 bins, every position; half with an outlier
  set.seed(93)
  for (i in 1:250) if (go(300)) {
    K <- sample(3:7, 1); theta <- 10^runif(1, 0, 6.5); sd <- sample(c(1e-6, 0.3, 1, 2, 4), 1); eta <- rnorm(K, 0, 1.2)
    p <- exp(eta + rnorm(1) * sd * (1:K) / K); p <- p / sum(p)
    x <- rgamma(K, theta * p); if (any(x < 1e-200)) next
    if (i %% 2 == 0) { j <- sample(K, 1); x[j] <- x[j] * exp(sample(c(-1, 1), 1) * runif(1, 3, 12) * sqrt(1 / (theta * p[j]) + sd^2 / 9)) }
    add(x / sum(x), theta, sd, eta, TRUE)
  }
}
if (part == "stored") {
  part <- commandArgs(TRUE)[2L]
  r <- readRDS(file.path(Sys.getenv("OUT", tempdir()), paste0("second-", part, ".rds")))
  if (all(r$bin == 1)) for (i in seq_len(nrow(r))) {
    s <- c(plogis(r$logit[i]), plogis(-r$logit[i]))
    three <- part %in% c("harsh", "ordinary")
    r$exact[i] <- exact(if (three) c(s[1], s[2] * c(0.55, 0.45)) else s, r$theta[i], r$sd[i],
                        log(c(r$p[i], (1 - r$p[i]) * if (three) c(0.6, 0.4) else 1)))
  }
}
cat("\n== ", part, ": ", nrow(r), " residuals, ", failed, " errors, ", round(proc.time()[3] - started), " s\n", sep = "")
saveRDS(r, file.path(Sys.getenv("OUT", tempdir()), paste0("second-", part, ".rds")))
cat("not blank but not finite:", sum(!r$blank & !is.finite(r$shown)), "; no exact value:", sum(is.na(r$exact)), "\n")
r <- r[!is.na(r$exact), ]
off <- function(z) is.finite(z) & abs(z - r$exact) > 0.1
band <- cut(abs(r$exact), c(0, 1, 2, 3, 4, 5, 7, 8, 9, 10, 15, Inf), include.lowest = TRUE)
newly <- r$blank & is.finite(r$first)
print(rbind(residuals = table(band), blank_first = table(band[is.na(r$first)]),
            wrong_first = table(band[off(r$first)]), right_now_blank = table(band[newly & !off(r$first)]),
            wrong_shown = table(band[off(r$shown)])))
cat("smallest wrong by the first calculation:", if (any(off(r$first))) min(abs(r$first[off(r$first)])), "\n")
if (any(off(r$shown))) {
  w <- r[off(r$shown), ]
  cat("WRONG AND SHOWN, smallest first\n")
  print(signif(head(w[order(abs(w$shown)), 1:8], 12), 4), row.names = FALSE)
}
