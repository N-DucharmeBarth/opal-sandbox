# Question 6 (#361): deviations at a bound. Opakapaka, simulated data, sigma_r 0.6. The upper (or
# lower) bound of the deviations is set at the largest (smallest) free estimate plus `gap`. Rules for
# the b of a deviation at a bound:
#   zero  as opal now: 0;   full  the prior variance (SE = 0: it cannot move);
#   H     1 - SE^2 / sigma^2 with the SE it would have without the bound: the inverse Hessian over all
#         deviations, held or not (other parameters at a bound stay out), at the same point.
# Refits until b changes by at most 0.001, at most 15, half steps from the sixth on.
source("lib.R"); a <- as.integer(commandArgs(TRUE)); m <- load_model("opaka"); sg <- .6; d <- list(col = 1:m$n, coli = 1:m$ni, copies = "once")
sim <- make_tape(m, d, sigma = sg); out <- NULL
rule_fn <- function(o, ti, how) function(f) { b <- b_formula(o, ti, f, 1, sg); at <- c(ti$z, ti$zi); held <- f$held[at]
  if (!any(held)) return(b); v <- c(b$b, b$bi); idx <- c(o$col, o$K + o$coli); h <- held[idx]
  v[h] <- switch(how, zero = 0, full = o$V0[h], H = { keep <- !(f$held[ti$free] & !ti$free %in% at)
    R <- tryCatch(chol(f$H[keep, keep]), error = function(e) NULL)
    if (is.null(R)) 0 else { s <- rep(NA, length(f$par)); s[ti$free[keep]] <- sqrt(diag(chol2inv(R))); pmin(pmax(o$V0 - (s[at][idx] / sg)^2, 0), o$V0)[h] } })
  if (how == "H" && !is.null(R)) { w <- pmin(pmax(o$V0 - (s[at][idx] / sg)^2, 0), o$V0); v <- w } # one matrix for all
  list(b = v[1:m$n], bi = v[-(1:m$n)]) }
for (r in a[1]:a[2]) { set.seed(361000 + r); dat <- simulate_data(m, sim, rnorm(m$n, 0, sg), rnorm(m$ni, 0, sg), sg, sg^2 / 2, sg^2 / 2)
  o <- make_tape(m, d, dat$index_obs, dat$comp_obs, sigma = sg); ti <- tape_info(m, o); free <- fit_iterate(o, ti, o$par, 1, sg); B <- quant(o, free$par)[["B0"]]
  z <- free$par[ti$z]
  for (side in c("upper", "lower")) for (gap in c(-.1, -.01, .003, .03)) { t2 <- ti
    if (side == "upper") t2$up[ti$z] <- max(z) + gap else t2$lo[ti$z] <- min(z) - gap
    j <- if (side == "upper") which.max(z) else which.min(z)
    for (how in c("zero", "full", "H")) { f <- fit_iterate(o, t2, pmin(pmax(o$par, t2$lo), t2$up), 1, sg, rule = rule_fn(o, t2, how))
      out <- rbind(out, data.frame(rep = r, side = side, gap = gap, rule = how, ok = f$ok, settled = f$settled, refits = f$refits, change = f$change,
        n_held = sum(f$held[t2$z]), b_free = free$b$b[j], b = f$b$b[j], B0_vs_free = 100 * (quant(o, f$par)[["B0"]] / B - 1))) } }
  write.csv(out, sprintf("%s/bounds-%d.csv", Sys.getenv("OUT", "/tmp"), a[1]), row.names = FALSE) }
s <- aggregate(cbind(settled, refits, abs(B0_vs_free), b, b_free, n_held) ~ rule + gap + side, out, mean); print(s, digits = 3)
