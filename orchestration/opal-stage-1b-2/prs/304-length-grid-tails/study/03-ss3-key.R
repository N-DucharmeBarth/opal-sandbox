# The age-length key of Stock Synthesis (AGE_LENGTH_KEY of Report.sso, sub-season 1) against
# length_grid_tails. Mean and SD at age come from the estimates in ss3.par and the growth
# equations, because Report.sso prints them with 6 digits. Rscript 03-ss3-key.R
#
# ADMB's cumd_norm() is formula 26.2.17 of Abramowitz and Stegun (1964), with an error up to
# 7.5e-8. With that formula by plain loops, every value of Report.sso comes out to its last digit; with
# the normal distribution as it is, opal differs from Report.sso by that error and its rounding.
source("common.R")
cumd_norm <- function(x) {
  t <- 1 / (1 + 0.2316419 * abs(x))
  q <- dnorm(x) * t * (0.319381530 + t * (-0.356563782 + t * (1.781477937 +
         t * (-1.821255978 + t * 1.330274429))))
  if (x > 0) 1 - q else q
}
by_loops <- function(lower, mean, sd, P = pnorm) {
  key <- matrix(NA, length(lower), length(mean))
  for (a in seq_along(mean)) for (i in seq_along(lower)) {
    above <- if (i < length(lower)) P((lower[i + 1] - mean[a]) / sd[a]) else 1
    below <- if (i > 1) P((lower[i] - mean[a]) / sd[a]) else 0
    key[i, a] <- above - below
  }
  key
}
read_key <- function(case, step) {
  x <- readLines(file.path(sandbox, "case-studies", case, "model-files/ss3", step, "Report.sso"),
                 warn = FALSE)
  x <- x[-seq_len(grep("^AGE_LENGTH_KEY", x)[1])]
  x <- x[-seq_len(grep("^Age:", x)[1])]
  x <- strsplit(trimws(x[seq_len(grep("^ *mean", x)[1] - 1)]), " +")
  lower <- as.numeric(vapply(x, `[[`, "", 1))
  key <- t(vapply(x, function(r) as.numeric(r[-1]), numeric(length(x[[1]]) - 1)))
  list(lower = sort(lower), key = key[order(lower), ])   # column 1 is age 0
}
growth <- function(age, L1, L2, k, A1, A2) {
  Linf <- L1 + (L2 - L1) / (1 - exp(-k * (A2 - A1)))
  Linf + (L1 - Linf) * exp(-k * (age - A1))
}
models <- list(
  "npo-swo" = {
    mean <- growth(1:14, 80.1, 226.3, 0.246, 0.5, 15)
    c(read_key("npo-swo", "07-index-month-1"), list(age = 1:14, mean = mean, sd = 0.1 * mean))
  },
  "npo-bsh" = {   # settles in mid-year: real age = age - 0.5, linear growth below age 1
    mean <- c(5 + (64.3 - 5) / 2, growth(2:20 - 0.5, 64.3, 245.2, 0.146, 1, 20))
    cv <- c(0.25, 0.25 + (mean[-1] - 64.3) * (0.1 - 0.25) / (245.2 - 64.3))
    c(read_key("npo-bsh", "02e-no-f-ballpark"), list(age = 1:20, mean = mean, sd = cv * mean))
  })
out <- do.call(rbind, lapply(names(models), function(n) {
  m <- models[[n]]
  ss3 <- m$key[, m$age + 1]
  upper <- c(m$lower[-1], 2 * max(m$lower) - rev(m$lower)[2])
  opal <- function(tails) ns$.opal_length_key(m$lower, upper, m$mean, m$sd, tails)
  told <- ss3 > 1e-8
  data.frame(model = n, bins = length(m$lower), ages = length(m$age),
             most_in_first_bin = max(ss3[1, ]), most_in_last_bin = max(ss3[nrow(ss3), ]),
             values = sum(told),
             equal_6_digits_with_cumd_norm =
               sum(signif(by_loops(m$lower, m$mean, m$sd, cumd_norm), 6)[told] == ss3[told]),
             accumulate = max(abs(opal("accumulate") - ss3)),
             renormalise = max(abs(opal("renormalise") - ss3)),
             accumulate_against_loops =
               max(abs(opal("accumulate") - by_loops(m$lower, m$mean, m$sd))))
}))
print(t(out)); write.csv(out, "results/ss3-key.csv", row.names = FALSE)
