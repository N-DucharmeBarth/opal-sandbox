# The one-step call opal_osa() makes with random effects (oneStepGeneric,
# discrete, range 0 to Inf), run on a model WITHOUT random effects, where the
# exact residual of each bin is known to lie in
# [qnorm(P(X < x)), qnorm(P(X <= x))] of its conditional distribution.
#   Rscript --no-init-file osa-dm-exact-check.R <opal checkout> [library]
a <- commandArgs(TRUE)
if (length(a) > 1) .libPaths(c(a[2], .libPaths()))
suppressMessages({library(testthat); library(opal)})
for (h in list.files(file.path(a[1], "tests", "testthat"), "^helper.*R$", full.names = TRUE)) source(h)

# The package's small test model, 4 samples of 15 length bins.
fixture <- function(family, counts) {
  x <- small_opal_object()
  d <- x$data
  n <- colSums(counts)
  fields <- list(switch = family, n_f = c(2L, 2L), fishery_f = 1:2,
    year_fi = list(1:2, 1:2), n_fi = list(n[1:2], n[3:4]), minbin = c(1L, 1L),
    maxbin = c(15L, 15L), obs_flat = as.vector(counts), obs_ints = as.vector(counts),
    obs_prop = as.vector(sweep(counts, 2, n, "/")))
  names(fields) <- paste0("lf_", names(fields))
  d[names(fields)] <- fields
  d$n_lf <- 4L
  d$wf_switch <- 0L
  x <- opal_build(opal_update(x, data = d))
  o <- opal_rtmb(x, fresh = TRUE)
  opal_attach_fit(x, list(par = o$par, objective = as.numeric(o$fn(o$par)), convergence = 0L),
                  check = FALSE)
}
comp_rows <- function(x) {
  o <- opal_rtmb(x, fresh = TRUE)
  opal:::.opal_composition_rows(x$data, o$env$parList(), o$report(o$env$last.par.best), "lf")
}
p <- comp_rows(fixture(1L, matrix(4, 15, 4)))[[1]]$predicted
p <- p / sum(p)
# 60 fish a sample; the last `empty` bins' fish moved into the bin before them.
draw <- function(empty, theta = 30, N = 60) {
  set.seed(1)
  sapply(1:4, function(i) {
    q <- rgamma(15, theta * p); y <- as.vector(rmultinom(1, N, q / sum(q)))
    if (empty > 0) { j <- 15 - empty; y[j] <- sum(y[j:15]); y[(j + 1):15] <- 0 }
    y
  })
}

for (empty in c(0, 3, 7)) for (family in c(1L, 3L)) {
  x <- fixture(family, draw(empty))
  bins <- do.call(rbind, lapply(comp_rows(x), function(row) {
    k <- length(row$predicted); y <- row$observed; lo <- hi <- rep(NA_real_, k)
    for (i in seq_len(k - 1)) {
      total <- sum(y[i:k]); if (total == 0) next
      if (family == 1L) {
        cdf <- function(z) stats::pbinom(z, total, row$predicted[i] / sum(row$predicted[i:k]))
      } else {
        al <- row$predicted * row$concentration; a1 <- al[i]; b1 <- sum(al[(i + 1):k])
        cdf <- function(z) if (z < 0) 0 else min(1, sum(exp(lchoose(total, 0:z) +
          lbeta(0:z + a1, total - 0:z + b1) - lbeta(a1, b1))))
      }
      lo[i] <- stats::qnorm(cdf(y[i] - 1)); hi[i] <- stats::qnorm(cdf(y[i]))
    }
    data.frame(index = row$observation_index, lo, hi, bin = seq_len(k), last = max(which(y > 0)))
  }))
  sel <- bins[!is.na(bins$lo), ]
  set.seed(1)
  z <- RTMB::oneStepPredict(opal_rtmb(x, fresh = TRUE),
    observation.name = if (family == 1L) "lf_obs_flat" else "lf_obs_ints",
    method = "oneStepGeneric", discrete = TRUE, subset = sel$index, seed = NULL,
    range = c(0, Inf), trace = FALSE)$residual
  if (length(z) == nrow(bins)) z <- z[sel$index]
  off <- !is.finite(z) | z < sel$lo - 0.05 | z > sel$hi + 0.05
  at_last <- sel$bin == sel$last
  cat(sprintf("%s empty %d: %d of %d bins outside their interval (%d non-finite); last bin with fish: %d of %d outside\n",
              if (family == 1) "multinomial" else "Dirichlet-mult", empty, sum(off), nrow(sel),
              sum(!is.finite(z)), sum(off & at_last), sum(at_last)))
}
