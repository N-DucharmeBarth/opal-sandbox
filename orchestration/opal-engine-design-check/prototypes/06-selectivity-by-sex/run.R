# Prototype 06: can one selectivity curve at length for both sexes, with a curve at age by
# sex, stand in for a curve at length by sex? A SKETCH, NOT CODE FOR OPAL.
#
# Question: the North Pacific blue shark base case (Stock Synthesis) gives the females of 12
# fisheries their own curve at length (offsets of peak and widths, and a scale), and one
# fishery (F18) a male curve of its own. A proposed rule for opal is one curve at length per
# fishery for all sexes, and a curve at age that may differ by sex. With the case study's own
# growth by sex, numbers at age and sample sizes: how closely can the rule give the
# selectivity at age and the lengths by sex of the catch of these fisheries?
#
# Method: everything is read from the report of the Stock Synthesis run (`bsh-extract.rds`,
# made by extract.R). For each fishery five models of the catch at length by sex:
#   ss3     the curves at length by sex of the report (the target);
#   scale   the male curve at length for both sexes, females times one number;
#   exact   the male curve at length for both, and for the females a value at every age
#           chosen so that their selectivity at age is the report's, exactly;
#   both    any common curve at length, with a value at every age for each sex that makes
#           the selectivity at age of both sexes the report's, exactly; the curve is chosen to
#           bring the lengths by sex as close as it can: the best the rule can do for both;
#   best    any common curve at length and any value at age by sex (25 ages x 2), fitted to
#           the target lengths by sex alone: the closest that the rule can come to the lengths.
# No opal function is used: this is arithmetic on keys, curves and numbers.
#
# Run: Rscript --no-init-file run.R        (about two minutes; base R only)

x <- readRDS("bsh-extract.rds")
results <- list()
check <- function(name, ok, value = NA_real_) {
  cat(sprintf("%-88s %-10s %s\n", name, format(signif(value, 3)), if (isTRUE(ok)) "ok" else "FAILED"))
  if (!isTRUE(ok)) stop("check failed: ", name, call. = FALSE)
}
n_age <- length(x$ages)
n_len <- length(x$lengths)
key <- x$key                                   # [length, age, sex]; sex 1 female, 2 male
sexes <- c("female", "male")

# Catch at length by sex, [length, sex]: numbers at age N[age, sex], a curve at length by
# sex c[length, sex] and a value at age by sex a[age, sex].
catch_at_length <- function(N, c, a = matrix(1, n_age, 2)) {
  sapply(1:2, function(g) as.vector(key[, , g] %*% (N[, g] * a[, g])) * c[, g])
}
# Selectivity at age by sex: the mean of the curve at length over the lengths of the age.
at_age <- function(c, a = matrix(1, n_age, 2)) {
  sapply(1:2, function(g) as.vector(t(key[, , g]) %*% c[, g]) * a[, g])
}
shares <- function(y) y / sum(y)
# The information lost when the lengths by sex are `p` and the model says `q` (sum of
# p log(p / q)): times the sample size, the expected loss of multinomial log-likelihood.
loss <- function(p, q) sum(ifelse(p > 0, p * log(p / q), 0))

# 1. Checks of the reading of the report ---------------------------------------------------

# 1.1 Selectivity at age from key and curve against the report's own (last year with data).
d <- max(sapply(seq_along(x$fleets), function(i) {
  c <- sapply(1:2, function(g) x$curve[[i]][[g]][nrow(x$curve[[i]][[g]]), ])
  max(abs(at_age(c) - x$at_age[[i]]))
}))
check("selectivity at age from key x curve at length against the report's, all 13 fisheries", d < 1e-4, d)

# 1.2 Expected lengths by sex of every sample against the report's (which adds a small
# constant to every bin).
numbers_of <- function(year) sapply(x$numbers, function(m) m[as.character(year), ])
worst <- 0
for (i in seq_along(x$fleets)) {
  s <- x$samples[x$samples$Fleet == x$fleets[i], ]
  years <- sort(unique(s$Yr))
  for (k in seq_along(years)) {
    c <- sapply(1:2, function(g) x$curve[[i]][[g]][k, ])
    p <- shares(catch_at_length(numbers_of(years[k]), c))
    e <- x$expected[x$expected$Fleet == x$fleets[i] & x$expected$Yr == years[k], ]
    e <- e[order(e$Sex, e$Bin), ]
    worst <- max(worst, abs(as.vector(p) - e$Exp / sum(e$Exp)))
  }
}
check("expected proportions by sex and length of all 216 samples against the report's", worst < 2e-3, worst)

# 2. The models, by fishery -------------------------------------------------------------

# The closest the rule can come to target lengths `target[length, sex]`: a common curve at
# length and a value at age by sex, by the usual iteration for a product of unknown factors
# (each factor in turn set so that its margin of the expected catch equals the target's).
closest <- function(N, target, c0, iterations = 3000) {
  c <- c0
  a <- matrix(1, n_age, 2)
  for (i in seq_len(iterations)) {
    base <- catch_at_length(N, cbind(1, 1)[rep(1, n_len), ], a)      # before the curve
    c <- rowSums(target) / pmax(rowSums(base), 1e-300)
    for (g in 1:2) {
      fitted <- pmax(base[, g] * c, 1e-300)
      # Expected catch of each age, and what the target says of it.
      of_age <- as.vector(t(key[, , g]) %*% c) * N[, g] * a[, g]
      wanted <- as.vector(t(key[, , g] * c) %*% (target[, g] / fitted)) * N[, g] * a[, g]
      a[, g] <- a[, g] * ifelse(of_age > 0, wanted / of_age, 1)
    }
  }
  list(curve = cbind(c, c), at_age = a)
}

# The common curve at length that is closest to the target lengths when the values at age
# of both sexes are set to give the selectivity at age `S`, from the start `c0`.
closest_with_ages <- function(N, target, S, c0) {
  p <- shares(target)
  values <- function(c) S / at_age(cbind(c, c))
  miss <- function(v) {
    c <- exp(v)
    loss(p, shares(catch_at_length(N, cbind(c, c), values(c))))
  }
  fit <- optim(log(pmax(c0, 1e-6)), miss, method = "BFGS", control = list(maxit = 300, reltol = 1e-12))
  c <- exp(fit$par)
  list(curve = cbind(c, c), at_age = values(c))
}

table <- list()
detail <- list()
for (i in seq_along(x$fleets)) {
  s <- x$samples[x$samples$Fleet == x$fleets[i], ]
  years <- sort(unique(s$Yr))
  last <- length(years)
  c_ss3 <- sapply(1:2, function(g) x$curve[[i]][[g]][last, ])
  # The numbers at age of the years with samples, weighted by sample size.
  w <- s$Nsamp_adj[match(years, s$Yr)]
  N <- Reduce(`+`, Map(function(y, w) w * numbers_of(y), years, w)) / sum(w)
  target <- catch_at_length(N, c_ss3)
  S <- at_age(c_ss3)
  male <- cbind(c_ss3[, 2], c_ss3[, 2])

  # scale: females times one number, which gives them their share of the catch.
  a_scale <- matrix(1, n_age, 2)
  a_scale[, 1] <- sum(target[, 1]) / sum(catch_at_length(N, male)[, 1])
  # exact: the females' value at each age gives the report's selectivity at age.
  a_exact <- matrix(1, n_age, 2)
  a_exact[, 1] <- S[, 1] / at_age(male)[, 1]
  # best: from two starts, to see that the iteration has one answer.
  best <- closest(N, target, male[, 1], 1000)
  best2 <- closest(N, target, rep(1, n_len), 1000)
  both <- closest_with_ages(N, target, S, male[, 1])
  # A second start for the fisheries with the most data only (it is the slow part).
  both2 <- if (sum(s$Nsamp_adj) > 100) closest_with_ages(N, target, S, rowMeans(c_ss3)) else both
  models <- list(scale = list(curve = male, at_age = a_scale),
                 exact = list(curve = male, at_age = a_exact), both = both, best = best)
  p <- shares(target)
  n_total <- sum(s$Nsamp_adj)
  row <- data.frame(fleet = x$names[i], samples = nrow(s), n = round(n_total),
                    female_share = round(sum(p[, 1]), 3),
                    female_scale = round(max(c_ss3[, 1]) / max(c_ss3[, 2]), 3))
  for (m in names(models)) {
    y <- catch_at_length(N, models[[m]]$curve, models[[m]]$at_age)
    q <- shares(y)
    Sm <- at_age(models[[m]]$curve, models[[m]]$at_age)
    # Selectivity at age, each sex as a share of the largest value over both sexes.
    row[[paste0(m, "_age")]] <- round(max(abs(Sm / max(Sm) - S / max(S))), 3)
    row[[paste0(m, "_bin")]] <- round(max(abs(q - p)), 4)
    row[[paste0(m, "_cm")]] <- round(sum(q[, 1] * x$lengths) / sum(q[, 1]) -
                                       sum(p[, 1] * x$lengths) / sum(p[, 1]), 1)
    row[[paste0(m, "_loglik")]] <- round(n_total * loss(p, q), 2)
  }
  row$both_start <- round(abs(n_total * loss(p, shares(catch_at_length(N, both2$curve, both2$at_age))) -
                                row$both_loglik), 2)
  row$best_start <- signif(max(abs(shares(catch_at_length(N, best2$curve, best2$at_age)) -
                                     shares(catch_at_length(N, best$curve, best$at_age)))), 2)
  table[[i]] <- row
  detail[[x$names[i]]] <- list(N = N, target = target, S = S, models = models, c_ss3 = c_ss3)
}
table <- do.call(rbind, table)
options(width = 200)
cat("\nBy fishery. n: sum of the adjusted sample sizes. female_scale: the top of the female curve over the\n",
    "top of the male curve. For each model: _age the largest difference in selectivity at age (as a share\n",
    "of the largest value); _bin the largest difference in a proportion by sex and length; _cm the\n",
    "difference in the mean length of the females caught; _loglik the expected loss of multinomial\n",
    "log-likelihood over all samples of the fishery.\n\n", sep = "")
print(table[, c("fleet", "samples", "n", "female_share", "female_scale")], row.names = FALSE)
for (m in c("scale", "exact", "both", "best")) {
  cat("\nModel:", m, "\n")
  print(table[, c("fleet", paste0(m, c("_age", "_bin", "_cm", "_loglik")))], row.names = FALSE)
}
cat("\nTotals of the expected loss of log-likelihood over the 13 fisheries: scale ",
    sum(table$scale_loglik), ", exact ", sum(table$exact_loglik), ", both ", sum(table$both_loglik), ", best ", sum(table$best_loglik),
    "\n", sep = "")

# 3. Checks of the numbers that carry the recommendation --------------------------------------

check("the 'best' model from two starts gives the same lengths (largest difference in a proportion)",
      max(table$best_start) < 2e-3, max(table$best_start))
check("'exact' and 'both' give the report's selectivity at age", max(table$exact_age, table$both_age) < 1e-6,
      max(table$exact_age, table$both_age))
cat("  'both' from a second start: difference in the loss of log-likelihood by fishery:",
    paste(table$both_start, collapse = " "), "\n")
check("'best' is at least as close to the lengths as 'exact' and 'scale' in every fishery",
      all(table$best_loglik <= table$exact_loglik + 0.01 & table$best_loglik <= table$scale_loglik + 0.01), 1)
# The loss by a second route: the multinomial log-likelihood of the expected counts under
# the target minus that under the model, summed sample by sample with each year's own
# numbers at age, for 'exact' in the fishery where it is largest.
i <- which.max(table$exact_loglik)
s <- x$samples[x$samples$Fleet == x$fleets[i], ]
second <- 0
for (k in seq_len(nrow(s))) {
  N <- numbers_of(s$Yr[k])
  years <- sort(unique(s$Yr))
  c <- sapply(1:2, function(g) x$curve[[i]][[g]][match(s$Yr[k], years), ])
  p <- shares(catch_at_length(N, c))
  male <- cbind(c[, 2], c[, 2])
  a <- matrix(1, n_age, 2)
  a[, 1] <- at_age(c)[, 1] / at_age(male)[, 1]
  q <- shares(catch_at_length(N, male, a))
  counts <- s$Nsamp_adj[k] * p
  second <- second + sum(counts * log(p)) - sum(counts * log(q))
}
cat(sprintf("  %s, model 'exact': loss %.2f with the average numbers at age, %.2f sample by sample\n",
            table$fleet[i], table$exact_loglik[i], second))
check("the largest loss of 'exact' by a second route (each sample with its own year) agrees within 25%",
      abs(second / table$exact_loglik[i] - 1) < 0.25, second)

# What the females' value at age looks like in 'exact' (is it a curve one could write down?).
cat("\nModel 'exact': the females' value at age (ages 1 to 20) relative to the males', by fishery\n")
shape <- t(sapply(detail, function(d) round(d$models$exact$at_age[2:21, 1], 2)))
colnames(shape) <- 1:20
print(shape)

write.csv(table, "results.csv", row.names = FALSE)
cat("\nAll checks passed. Results are in results.csv.\n")
