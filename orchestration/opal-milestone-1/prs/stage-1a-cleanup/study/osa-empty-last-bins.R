# opal_osa() on composition samples whose last bins are empty: multinomial
# against Dirichlet-multinomial, with and without random = "rdev_y", on the
# Opakapaka example model. Its samples nearly all have fish in the plus group,
# so the last three bins of 12 of its samples are emptied. No CPUE likelihood
# (its residuals take 10 minutes with random effects) and no optimisation:
# the residuals are at the starting values.
#   Rscript --no-init-file osa-empty-last-bins.R <opal checkout> [library]
a <- commandArgs(TRUE)
if (length(a) > 1) .libPaths(c(a[2], .libPaths()))
suppressMessages({library(testthat); library(opal)})
for (h in list.files(file.path(a[1], "tests", "testthat"), "^helper.*R$", full.names = TRUE)) source(h)
q <- function(x) suppressMessages(suppressWarnings(x))

src <- setup_legacy_sources()$opakapaka
e <- new.env(); utils::data("opaka_lf", package = "opal", envir = e)
wide <- tidyr::pivot_wider(e$opaka_lf, id_cols = c("fishery", "year", "month", "ts"),
                           names_from = "bin", values_from = "value", values_fill = 0)
wide <- wide[order(wide$fishery, wide$ts), ]
wide <- wide[wide$fishery %in% c(1, 3), ]
bins <- setdiff(names(wide), c("fishery", "year", "month", "ts"))
bins <- bins[order(as.numeric(bins))]
# Samples of 30 to 150 fish: six of fishery 1 and up to six of fishery 3,
# without fish in the last three bins.
n <- rowSums(wide[bins])
use <- which(n >= 30 & n <= 150)
wide <- wide[sort(unlist(lapply(split(use, wide$fishery[use]), utils::head, 6))), ]
wide[utils::tail(bins, 3)] <- 0
cat("samples:", nrow(wide), " fish:", round(rowSums(wide[bins])), "\n")

fit <- function(distribution, random) {
  d <- q(prep_lf_data(src$data, wide, lf_keep_fisheries = c(1, 3), lf_switch = distribution,
                      lf_addtocomp = 1e-10))
  par <- src$parameters; map <- src$map
  if (random) map$rdev_y <- NULL
  d$cpue_switch <- 0L
  x <- opal_build(q(opal_obj(d, par, map, random = if (random) "rdev_y" else character())))
  o <- opal_rtmb(x, fresh = TRUE)
  q(opal_attach_fit(x, list(par = o$par, objective = as.numeric(o$fn(o$par)), convergence = 0L),
                    check = FALSE))
}

# The conditional interval [qnorm(P(X < x)), qnorm(P(X <= x))] of each bin of
# one sample, in bin order, at the fit's predictions (at the random effects'
# modes: with random effects a close reference, not the marginal one).
interval <- function(row) {
  # Whole fish, as the residuals take them (empty bins hold only addtocomp).
  y <- floor(row$observed + 0.5); k <- length(y); family <- row$family
  out <- matrix(NA_real_, k, 2)
  for (i in seq_len(k - 1)) {
    total <- sum(y[i:k]); if (total == 0 || sum(row$predicted[i:k]) == 0) next
    mass <- if (family == 1L) {
      stats::dbinom(0:total, total, row$predicted[i] / sum(row$predicted[i:k]))
    } else {
      al <- row$predicted * row$concentration; a1 <- al[i]; b1 <- sum(al[(i + 1):k])
      exp(lchoose(total, 0:total) + lbeta(0:total + a1, total - 0:total + b1) - lbeta(a1, b1))
    }
    z <- function(v) if (sum(mass[0:total > v]) < 0.5)
      stats::qnorm(sum(mass[0:total > v]), lower.tail = FALSE) else stats::qnorm(sum(mass[0:total <= v]))
    out[i, ] <- c(z(y[i] - 1), z(y[i]))
  }
  out
}

all <- list()
for (distribution in c("multinomial", "dirichlet_multinomial")) for (random in c(FALSE, TRUE)) {
  x <- fit(distribution, random)
  o <- opal_rtmb(x, fresh = TRUE)
  o$fn(o$par)
  rows <- opal:::.opal_composition_rows(x$data, o$env$parList(par = o$env$last.par.best),
    o$report(o$env$last.par.best), "lf")
  t0 <- proc.time()[["elapsed"]]
  z <- opal_derived(q(opal_osa(x, seed = 1)), "osa")$residuals
  cat(distribution, "random", random, ": opal_osa()", round(proc.time()[["elapsed"]] - t0), "s\n")
  z <- z[z$type == "lf", ]
  for (i in seq_along(rows)) {
    s <- z[z$row == unique(z$row)[i], ]
    bin <- which(s$reason %in% c("", "non-finite residual"))
    exact <- interval(rows[[i]])[bin, , drop = FALSE]
    r <- s$residual[bin]
    all[[length(all) + 1]] <- data.frame(dist = distribution, random = random, sample = i, bin = bin,
      fish = floor(s$observed[bin] + 0.5), at_last = bin == max(which(floor(s$observed + 0.5) > 0)),
      residual = r,
      lo = exact[, 1], hi = exact[, 2])
  }
}
res <- do.call(rbind, all)
res$outside <- !is.finite(res$residual) | res$residual < res$lo - 0.05 | res$residual > res$hi + 0.05
cat("\n")
out <- do.call(rbind, lapply(split(res, list(res$at_last, res$random, res$dist), drop = TRUE), function(d)
  data.frame(dist = d$dist[1], random = d$random[1],
    where = if (d$at_last[1]) "last bin with fish" else "other bins", bins = nrow(d),
    nonfinite = sum(!is.finite(d$residual)), outside_interval = sum(d$outside),
    mean = round(mean(d$residual[is.finite(d$residual)]), 2),
    sd = round(stats::sd(d$residual[is.finite(d$residual)]), 2))))
print(out, row.names = FALSE)
cat("\nThe last bin with fish of the first samples:\n")
print(res[res$at_last & res$sample <= 4, c("dist", "random", "sample", "bin", "fish", "residual", "lo", "hi")],
      row.names = FALSE, digits = 3)
