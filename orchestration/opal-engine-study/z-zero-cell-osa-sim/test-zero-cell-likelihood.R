# Zero-cell composition likelihood (as it would go into tests/testthat/ of opal, next to test-likelihoods-length.R).
# The row log-likelihood with the zero-cell shortcut (options(opal.skip_zero_cells = TRUE), engine-validation patch)
# is checked against stats::dmultinom() and RTMBdist::ddirmult() on rows with empty cells, to 1e-12 (relative).
library(RTMB)

skip_if_no_shortcut <- function() testthat::skip_if_not(
  exists(".opal_skip_zero_cells", asNamespace("opal"), inherits = FALSE),
  "opal built without the zero-cell shortcut")

# One composition row, one fishery: pla maps age a to length bin a, so the predicted row is catch / sum(catch)
# (get_length_like adds lf_addtocomp and renormalises; the reference below does the same).
zc_row_args <- function(counts, catch, log_tau, lf_switch, addtocomp = 1e-8) {
  n_len <- length(counts)
  list(lf_obs_flat = as.numeric(counts), lf_obs_ints = as.integer(counts), lf_obs_prop = counts / sum(counts),
       catch_pred_fya = array(catch, dim = c(1L, 1L, n_len)), pla = diag(n_len),
       lf_n_f = 1L, lf_fishery_f = 1L, lf_year_fi = list(1L), lf_n_fi = list(sum(counts)),
       lf_minbin = 1L, lf_maxbin = n_len, removal_switch_f = 0L, lf_switch = lf_switch,
       n_len = n_len, n_lf = 1L, log_lf_tau = log_tau, lf_addtocomp = addtocomp,
       lf_n_int_fi = list(as.integer(sum(counts))))
}
zc_pred <- function(catch, addtocomp = 1e-8) { p <- catch + addtocomp; p / sum(p) }

zc_cases <- function() {
  set.seed(20261218)
  out <- list()
  for (total in c(5L, 40L, 300L)) for (nbin in c(6L, 15L)) for (k in 1:3) {
    catch <- rexp(nbin) + 0.01
    p <- catch / sum(catch)
    counts <- as.numeric(rmultinom(1, total, p ^ 2 / sum(p ^ 2)))   # sharper than p: forces empty cells
    if (k == 3L) { counts[] <- 0; counts[c(2L, nbin)] <- c(total - 1L, 1L) }   # all but two cells empty
    if (!any(counts == 0)) { lo <- which.min(counts); hi <- which.max(counts); counts[hi] <- counts[hi] + counts[lo]; counts[lo] <- 0 }   # at least one empty cell
    stopifnot(any(counts == 0), sum(counts) == total)
    out[[length(out) + 1L]] <- list(counts = counts, catch = catch)
  }
  out
}

test_that("multinomial row log-likelihood with the shortcut matches stats::dmultinom on rows with empty cells", {
  skip_if_no_shortcut()
  old <- options(opal.skip_zero_cells = TRUE); on.exit(options(old), add = TRUE)
  for (cs in zc_cases()) for (lt in c(-1, 0, 1.5)) {   # log_lf_tau has no role for the multinomial
    lp <- do.call(opal::get_length_like, zc_row_args(cs$counts, cs$catch, lt, lf_switch = 1L))
    expect_equal(-lp[1], stats::dmultinom(cs$counts, prob = zc_pred(cs$catch), log = TRUE), tolerance = 1e-12)
  }
})

test_that("Dirichlet-multinomial row log-likelihood with the shortcut matches RTMBdist::ddirmult on rows with empty cells", {
  skip_if_no_shortcut()
  old <- options(opal.skip_zero_cells = TRUE); on.exit(options(old), add = TRUE)
  for (cs in zc_cases()) for (lt in c(-1, 0, 1.5, 3)) {   # alpha sums exp(lt) = 0.37 ... 20
    lp <- do.call(opal::get_length_like, zc_row_args(cs$counts, cs$catch, lt, lf_switch = 3L))
    ref <- RTMBdist::ddirmult(cs$counts, size = sum(cs$counts), alpha = zc_pred(cs$catch) * exp(lt), log = TRUE)
    expect_equal(-lp[1], ref, tolerance = 1e-12)
  }
})

test_that("the shortcut agrees with the full evaluation to 1e-12 for both families", {
  skip_if_no_shortcut()
  for (cs in zc_cases()) for (sw in c(1L, 3L)) {
    a <- withr::with_options(list(opal.skip_zero_cells = FALSE),
           do.call(opal::get_length_like, zc_row_args(cs$counts, cs$catch, 0.7, sw)))
    b <- withr::with_options(list(opal.skip_zero_cells = TRUE),
           do.call(opal::get_length_like, zc_row_args(cs$counts, cs$catch, 0.7, sw)))
    expect_equal(b[1], a[1], tolerance = 1e-12)
  }
})

test_that("the shortcut is switched off for OSA and simulation observation classes", {
  skip_if_no_shortcut()
  f <- get(".opal_skip_zero_cells", asNamespace("opal"))
  withr::with_options(list(opal.skip_zero_cells = TRUE), {
    expect_true(f(c(0, 1)))
    expect_false(f(structure(list(), class = "osa")))
    expect_false(f(structure(list(), class = "simref")))
  })
  withr::with_options(list(opal.skip_zero_cells = NULL), expect_false(f(c(0, 1))))
})
