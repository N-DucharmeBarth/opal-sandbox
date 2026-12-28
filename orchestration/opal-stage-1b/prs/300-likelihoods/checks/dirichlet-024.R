# Far Dirichlet residuals of fits with random effects in the released opal 0.2.4 (S8 of
# review.md), through its own .opal_osa_composition() and .opal_ddirichlet().
# Rscript --no-init-file dirichlet-024.R > dirichlet-024.txt
# Needs a checkout of the tag v0.2.4 in OPAL_024, RTMB 2.0, TMB 1.9.25.
suppressMessages(pkgload::load_all(Sys.getenv("OPAL_024", "/home/user/opal-review024"),
                                   quiet = TRUE))
options(width = 120)
total <- function(v) max(v) + log(sum(exp(v - max(v))))
z_of <- function(lower, upper) {
  if (is.na(lower) || is.na(upper)) return(NA_real_)
  if (lower < upper) qnorm(lower, log.p = TRUE) else -qnorm(upper, log.p = TRUE)
}
# One sample `x`; bin j has probability proportional to exp(eta[j] + u j / K), u ~ N(0, sd).
# The residual of its first bin.
shown <- function(x, theta, sd, eta) {
  K <- length(x)
  observed <- x
  object <- RTMB::MakeADFun(function(parameters) {
    observed <- RTMB::OBS(observed)
    p <- exp(eta + parameters$u * seq_len(K) / K)
    -opal:::.opal_ddirichlet(observed, alpha = theta * p / sum(p), log = TRUE) -
      RTMB::dnorm(parameters$u, 0, sd, log = TRUE) + 0 * parameters$fixed
  }, list(fixed = 0, u = 0), random = "u", silent = TRUE)
  object$fn()
  rows <- list(list(family = 2L, include = TRUE, observed = x, predicted = exp(eta),
                    concentration = theta, lambda = 1, observation_index = seq_len(K)))
  warned <- FALSE
  r <- withCallingHandlers(opal:::.opal_osa_composition(object, "observed", rows, 1L),
    warning = function(w) {
      # RTMB's own qnorm() of its unused residual.
      if (!grepl("NaNs produced", conditionMessage(w))) warned <<- TRUE
      invokeRestart("muffleWarning")
    })
  data.frame(shown = if (r$reason[1L] == "") r$residual[1L] else NA, warned)
}
exact <- function(x, theta, sd, eta) {
  K <- length(x)
  s <- x[1L] / sum(x)
  u <- if (sd < 1e-3) 0 else seq(-60, 60, length.out = 60001) * sd
  p <- outer(seq_len(K), u, function(j, u) eta[j] + u * j / K)
  p <- exp(sweep(p, 2, apply(p, 2, max)))
  p <- t(p) / colSums(p)
  a <- theta * p[, 1L]
  b <- theta * rowSums(p[, -1L, drop = FALSE])
  w <- if (sd < 1e-3) 0 else dnorm(u, 0, sd, log = TRUE)
  tail <- function(lower) {
    v <- w + pbeta(s, a, b, lower.tail = lower, log.p = TRUE)
    total(v[!is.na(v)])
  }
  z_of(tail(TRUE) - total(w), tail(FALSE) - total(w))
}
summarise <- function(title, r) {
  r <- r[is.finite(r$exact), ]
  r$error <- abs(r$shown - r$exact)
  wrong <- r[which(r$error > 0.1), ]
  cat("\n", title, "\n", sep = "")
  cat(nrow(r), "residuals,", sum(is.na(r$shown)), "blank,", nrow(wrong), "wrong by more than 0.1,",
      sum(wrong$warned), "of them with a warning\n")
  band <- cut(abs(r$exact), c(0, 3, 5, 6, 7, 8, 9, 10, 15, Inf))
  print(rbind(residuals = table(band), blank = table(band[is.na(r$shown)]),
              wrong = table(band[which(r$error > 0.1)])))
  if (!nrow(wrong)) return(invisible())
  cat("smallest size shown ", format(min(abs(wrong$shown)), digits = 3),
      ", smallest exact size ", format(min(abs(wrong$exact)), digits = 3),
      ", smallest theta ", format(min(wrong$theta), digits = 3), ", wrong side ",
      sum(sign(wrong$shown) != sign(wrong$exact)), "\nThe smallest shown, then the smallest exact:\n",
      sep = "")
  keep <- c("theta", "p", "sd", "logit", "exact", "shown")
  print(signif(head(wrong[order(abs(wrong$shown)), keep], 5), 4), row.names = FALSE)
  print(signif(head(wrong[order(abs(wrong$exact)), keep], 5), 4), row.names = FALSE)
}
one <- function(theta, p, sd, logit, eta, rest = 1) {
  x <- c(plogis(logit), plogis(-logit) * rest)
  if (min(x) < 1e-250) return(NULL)
  data.frame(theta, p, sd, logit, exact = exact(x, theta, sd, eta), shown(x, theta, sd, eta))
}
collect <- function(n, draw) do.call(rbind, lapply(seq_len(n), draw))

cat("THE CASE OF S8\n")
print(one(449600, 0.08188, 3, -44.63, log(c(0.08188, 1 - 0.08188))), digits = 4, row.names = FALSE)

# The 674 of review.md: two bins, the first far too small.
set.seed(77)
aimed <- collect(674, function(i) {
  theta <- 10^runif(1, 2.5, 8)
  sd <- sample(c(0.5, 1, 1.5, 2, 3), 1)
  p <- plogis(runif(1, -5, 2))
  logit <- qlogis(p) - runif(1, 5, 18) * sd
  if (plogis(logit) < 1e-200) return(NULL)
  one(theta, p, sd, logit, log(c(p, 1 - p)))
})
summarise("AIMED: two bins, theta 300 to 1e8, SD of the logit sd / 2", aimed)

# Ordinary ones as in dirichlet-narrow.R: simulated, every third moved by 2.5 SD.
set.seed(3)
ordinary <- collect(700, function(i) {
  sd <- sample(c(0.05, 0.3, 1, 2), 1)
  theta <- 10^runif(1, 0.3, 8)
  p <- plogis(runif(1, -7, 2))
  eta <- log(c(p, (1 - p) * c(0.6, 0.4)))
  e <- exp(eta + rnorm(1) * sd * (1:3) / 3)
  e <- e / sum(e)
  logit <- qlogis(rbeta(1, theta * e[1], theta * (1 - e[1])))
  if (i %% 3 == 0) logit <- logit + sample(c(-1, 1), 1) * 2.5 * sqrt(1 / (theta * p * (1 - p)))
  if (!is.finite(logit)) return(NULL)
  one(theta, p, sd, logit, eta, c(0.55, 0.45))
})
summarise("ORDINARY: three bins, theta 2 to 1e8, simulated", ordinary)

# Next to no random effect: the state of a sample whose random effects are known from others.
# Exact from the beta distribution.
set.seed(4)
known <- collect(1500, function(i) {
  theta <- 10^runif(1, 0.3, 8)
  p <- plogis(runif(1, -5, 2))
  logit <- qlogis(p) + runif(1, -9, 9) * sqrt(1 / (theta * p * (1 - p)))
  one(theta, p, 1e-6, logit, log(c(p, 1 - p)))
})
summarise("RANDOM EFFECT KNOWN: two bins, theta 2 to 1e8, up to about 9 SDs off", known)
cat("\nThe same by theta, exact size below 5: residuals, blank, wrong\n")
near <- known[which(abs(known$exact) < 5), ]
size <- cut(near$theta, 10^c(0, 2, 3, 4, 5, 6, 7, 8))
print(rbind(n = table(size), blank = table(size[is.na(near$shown)]),
            wrong = table(size[which(abs(near$shown - near$exact) > 0.1)])))

# The same on a grid: error by theta and distance, share expected 0.5 (the narrowest).
cat("\nError (shown minus exact), p = 0.5, random effect known; columns: SDs above the mean\n")
theta <- 10^seq(5, 7.5, by = 0.25)
error <- t(vapply(theta, function(theta) vapply(c(0.5, 1, 2, 3, 4, 5, 7), function(z) {
  r <- one(theta, 0.5, 1e-6, z * 2 / sqrt(theta), log(c(0.5, 0.5)))
  r$shown - r$exact
}, 1), numeric(7)))
dimnames(error) <- list(theta = signif(theta, 2), z = c(0.5, 1, 2, 3, 4, 5, 7))
print(round(error, 2))

# The whole path: opal_osa() of the small opal fit in 0.2.4's own tests, Dirichlet samples of
# `size` (theta is 1 per fish), simulated from the fit. Recruitment deviations have SD 1e-4,
# so the beta distribution at the fitted proportions is exact.
cat("\nOPAL_OSA() OF A SMALL OPAL FIT, ordinary data\n")
lines <- readLines(file.path(Sys.getenv("OPAL_024", "/home/user/opal-review024"),
                             "tests/testthat/test-osa-random-effects.R"))
eval(parse(text = lines[seq_len(grep("^# Log indices with errors", lines) - 1L)]))
for (size in c(1e3, 1e5, 1e6, 3e6, 1e7)) {
  set.seed(1)
  x <- suppressWarnings(osa_random_object(2L, sizes = rep(size, 4)))
  heard <- NULL
  r <- withCallingHandlers(suppressMessages(opal_derived(opal_osa(x), "osa"))$residuals,
    warning = function(w) {
      heard <<- c(heard, conditionMessage(w))
      invokeRestart("muffleWarning")
    })
  r <- r[r$type != "cpue", ]
  r$exact <- NA_real_
  for (k in split(seq_len(nrow(r)), paste(r$type, r$row))) for (j in seq_along(k)[-length(k)]) {
    later <- k[seq.int(j, length(k))]
    share <- r$observed[k[j]] / sum(r$observed[later])
    a <- size * r$predicted[k[j]] / sum(r$predicted[k])
    b <- size * sum(r$predicted[later[-1L]]) / sum(r$predicted[k])
    r$exact[k[j]] <- z_of(pbeta(share, a, b, log.p = TRUE),
                          pbeta(share, a, b, lower.tail = FALSE, log.p = TRUE))
  }
  r <- r[!is.na(r$exact), ]
  wrong <- r[which(abs(r$residual - r$exact) > 0.1), ]
  cat("concentration", format(size), ":", nrow(r), "residuals, largest exact",
      round(max(abs(r$exact)), 2), ",", sum(is.na(r$residual)), "blank,", nrow(wrong), "wrong\n")
  if (length(heard)) cat("  warning:", substr(heard, 1, 130), "\n")
  if (nrow(wrong)) print(round(head(wrong[order(abs(wrong$exact)), c("exact", "residual")], 10), 2),
                         row.names = FALSE)
}
