# S8 (#300): Dirichlet residuals with a random effect, calculated once and with the second scale,
# against integration over the effect. Rscript --no-init-file dirichlet-two-scales.R <part>
# Needs opal (tmp-300-s8) in OPAL, default /home/user/opal-300; its test file gives predict_model().
opal <- Sys.getenv("OPAL", "/home/user/opal-300")
suppressMessages(devtools::load_all(opal, quiet = TRUE)); library(testthat)
test <- readLines(file.path(opal, "tests/testthat/test-engine-predict.R"))
eval(parse(text = test[seq_len(grep("^# Values ---", test) - 1)]))
total <- function(v) max(v) + log(sum(exp(v - max(v))))
# Residual of the first bin; `s` its share, u ~ N(0, sd) moves the logits as in predict_model().
exact <- function(s, theta, sd, eta) {
  K <- length(eta)
  u <- if (sd < 1e-3) 0 else seq(-40, 40, length.out = 80001) * sd
  p <- outer(seq_len(K), u, function(j, u) exp(eta[j] + u * j / K))
  p <- t(p) / colSums(p)
  a <- theta * p[, 1]
  b <- theta * rowSums(p[, -1, drop = FALSE])
  w <- dnorm(u, 0, sd, log = TRUE)
  tail <- function(lower) total(w + pbeta(s, a, b, lower.tail = lower, log.p = TRUE)) - total(w)
  if (tail(TRUE) < tail(FALSE)) qnorm(tail(TRUE), log.p = TRUE) else -qnorm(tail(FALSE), log.p = TRUE)
}
# The same function with one scale only: the second is asked for only above 1e9.
now <- get(".opal_predict_shares", asNamespace("opal"))
once <- eval(parse(text = gsub("abs(z) <= 1)", "abs(z) <= 1e9)", deparse(now), fixed = TRUE)))
environment(once) <- environment(now)
stopifnot(!identical(body(once), body(now)))
one <- function(s, theta, sd, eta) {
  x <- rbind(c(s, (1 - s) * exp(eta[-1]) / sum(exp(eta[-1]))))
  m <- predict_model(x, "dirichlet", theta, sd, eta)
  ask <- function() suppressWarnings(predict_ends(m))[1, ]
  t1 <- system.time(a <- with_mocked_bindings(ask(), .opal_predict_shares = once, .package = "opal"))[3]
  t2 <- system.time(b <- ask())[3]
  data.frame(sd, theta, p1 = exp(eta[1]) / sum(exp(eta)), exact = exact(s, theta, sd, eta), once = a$z,
             now = b$z, blank1 = a$reason != "", reason = b$reason, t1, t2)
}
bins <- function(p1) log(c(p1, (1 - p1) * 0.6, (1 - p1) * 0.4))
r <- NULL
add <- function(...) if (all(is.finite(c(...))) && ..1 > 1e-300 && ..1 < 1 - 1e-12) r <<- rbind(r, one(...))
part <- commandArgs(TRUE)[1]
if (part == "extreme") {
  for (sd in c(1e-6, 0.1, 0.5, 1.5)) for (theta in c(0.5, 5, 50, 500, 5e3, 5e4, 1e6, 1e8)) {
    for (p1 in c(0.3, 0.01, 1e-4)) for (z in c(-25, -12, -5, -2, -0.5, 0, 0.7, 2, 5, 12, 25)) {
      width <- sqrt(1 / (theta * p1) + 1 / (theta * (1 - p1)) + (sd * 0.5)^2)
      add(plogis(qlogis(p1) + z * width), theta, sd, bins(p1))
    }
  }
}
if (part %in% c("ordinary", "strong")) {
  set.seed(5)
  for (i in seq_len(if (part == "ordinary") 700 else 300)) {
    sd <- sample(if (part == "ordinary") c(0.05, 0.3, 1, 2) else c(2, 4, 8), 1)
    theta <- 10^(if (part == "ordinary") runif(1, 0.3, 7) else runif(1, 2, 8))
    p1 <- plogis(runif(1, -7, 2))
    e <- exp(bins(p1) + rnorm(1) * sd * (1:3) / 3)
    e <- e / sum(e)
    s <- rbeta(1, theta * e[1], theta * (1 - e[1]))
    if (i %% 3 == 0) {
      s <- plogis(qlogis(s) + sample(c(-1, 1), 1) * 2.5 * sqrt(1 / (theta * p1) + 1 / (theta * (1 - p1))))
    }
    add(s, theta, sd, bins(p1))
  }
}
if (part == "aimed") {
  # Two bins, a strong effect and an observation 6 to 25 SDs off.
  set.seed(8)
  for (i in 1:600) {
    p1 <- plogis(runif(1, -5, 2))
    logit_sd <- runif(1, 0.5, 2.5)
    s <- plogis(qlogis(p1) + sample(c(-1, 1), 1) * runif(1, 4, 25) * logit_sd)
    add(s, 10^runif(1, 3, 8), 2 * logit_sd, log(c(p1, 1 - p1)))
  }
}
saveRDS(r, file.path(Sys.getenv("OUT", tempdir()), paste0("two-scales-", part, ".rds")))
wrong <- function(z) is.finite(z) & abs(z - r$exact) > 0.05
size <- cut(abs(r$exact), c(0, 1, 2, 3, 5, 7, 8, 9, 10, 15, Inf), include.lowest = TRUE)
new <- r$reason != "" & !r$blank1
cat("==", part, nrow(r), "values\nwrong shown, once:", sum(wrong(r$once)), " now:", sum(wrong(r$now)),
    " smallest shown, once:", min(abs(r$once[wrong(r$once)]), Inf), "\nblank, once:", sum(r$blank1),
    " now:", sum(r$reason != ""), "\nseconds, once:", sum(r$t1), " now:", sum(r$t2), "\n")
print(table(exact = size, state = ifelse(!new, "as before", ifelse(wrong(r$once), "wrong, now blank", "right, now blank"))))
print(table(reason = r$reason[new]))
print(head(r[new, ][order(abs(r$exact[new])), ], 8), digits = 4)
if (any(wrong(r$now))) print(head(r[wrong(r$now), ][order(abs(r$now[wrong(r$now)])), ], 20), digits = 4)
