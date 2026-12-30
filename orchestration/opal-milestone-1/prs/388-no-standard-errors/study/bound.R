# Parameter held at a bound: standard errors from the whole Hessian (what
# sdreport() gives there) over those of the model with it fixed at the bound
# (the inverse of the free block at the same point), checked by one refit.
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
nm <- function(p) opal:::.opal_expand_parameter_names(names(p))
se <- function(H) { v <- diag(solve(H)); v[v < 0] <- NaN; sqrt(v) }
i <- opaka_quickstart_inputs(); map <- i$map
for (n in c("log_h", "log_k", "log_L2")) map[[n]] <- NULL
x <- q(opal_build(opal_obj(i$data, i$parameters, map)))
best <- q(opal_fit(x, check = FALSE, newton_steps = 10L))
obj <- opal_rtmb(best); par <- best$fit$opt$par; H <- obj$he(par); s0 <- setNames(se(H), nm(par))
cat("free optimum: max grad", max(abs(obj$gr(par))), "min eig", min(eigen(H)$values), "\n")
C <- cov2cor(solve(H)); dimnames(C) <- list(nm(par), nm(par))
for (n in c("log_B0", "log_h", "log_k", "log_L2", "log_cpue_q[1]", paste0("par_sel[", 1:5, "]")))
  cat(n, signif(par[match(n, nm(par))], 4), "se", signif(s0[n], 3), "max |cor|", round(max(abs(C[n, colnames(C) != n])), 2), "\n")
one <- function(name, side, k) {
  j <- match(name, nm(par))
  b <- best$bounds; v <- par[[j]] + side * k * s0[[j]]
  if (side < 0) b$upper[j] <- v else b$lower[j] <- v
  p <- best$fit$parameters
  block <- names(par)[j]; el <- sum(names(par)[seq_len(j)] == block)
  where <- if (is.null(map[[block]])) el else which(as.integer(map[[block]]) == el)
  p[[block]][where] <- v
  y <- q(opal_build(opal_update(best, parameters = p, bounds = b)))
  f <- q(opal_fit(y, check = FALSE, newton_steps = 10L))
  o <- opal_rtmb(f); pr <- f$fit$opt$par; g <- as.vector(o$gr(pr)); H <- o$he(pr)
  held <- opal:::.opal_kkt_held(pr, g, f$bounds$lower, f$bounds$upper)
  if (!held[j]) return(cat(name, "not held\n"))
  full <- se(H); fixed <- rep(NA_real_, length(pr)); fixed[!held] <- se(H[!held, !held])
  r <- (full / fixed)[!held]; names(r) <- nm(pr)[!held]
  cat(sprintf("%-14s %-5s %g SE | grad %.3g | held %d | free grad %.1g | full PD %s | free params %d: median %.2f max %.2f (%s), >1.5x %d | B0 %.2f | q %.2f, %.2f\n",
    name, if (side < 0) "upper" else "lower", k, g[j], sum(held), max(abs(g[!held])),
    opal:::.opal_hessian_pd(H)$positive, sum(!held), median(r, na.rm = TRUE), max(r, na.rm = TRUE),
    names(which.max(r)), sum(r > 1.5, na.rm = TRUE), r["log_B0"], r["log_cpue_q[1]"], r["log_cpue_q[2]"]))
  list(f = f, fixed = fixed, held = held, j = j, v = v, block = block, el = where, y = y)
}
keep <- NULL
for (name in c("log_B0", "log_h", "log_k", "log_L2", "par_sel[1]", "par_sel[2]", "par_sel[4]", "log_cpue_q[1]"))
  for (k in c(1, 3)) {
    r <- tryCatch(one(name, -1, k), error = function(e) { cat(name, k, "upper:", conditionMessage(e), "\n"); NULL })
    if (is.null(r)) r <- tryCatch(one(name, 1, k), error = function(e) { cat(name, k, "lower:", conditionMessage(e), "\n"); NULL })
    if (name == "log_h" && !is.null(r)) keep <- r
  }
# the refit with log_h fixed at its bound, as the message will advise
if (!is.null(keep)) {
  m <- map; m$log_h <- factor(NA)
  y <- q(opal_build(opal_obj(i$data, keep$f$fit$parameters, m)))
  f <- q(opal_fit(y, check = FALSE, newton_steps = 10L)); o <- opal_rtmb(f)
  a <- se(o$he(f$fit$opt$par)); b <- keep$fixed[!keep$held]
  cat("refit check (log_h fixed): refit SE / free-block SE", range(a / b), "max grad", max(abs(o$gr(f$fit$opt$par))), "\n")
}
# the stored case-study fits that have a parameter at a bound
for (case in c("npo-bsh", "swpo-alb", "npo-swo", "epo-bet")) {
  o <- readRDS(file.path("/home/user/opal-sandbox/case-studies", case, "vignettes/data", paste0(case, "-opal-fits.rds")))
  for (n in intersect(c("O1", "O2", "O2b", "D", "O1-mid", "O1-noLF", "O1-noS6"), names(o))) {
    r <- tryCatch({
      fit <- o[[n]]; ob <- q(opal_rtmb(fit)); p <- fit$fit$opt$par; g <- as.vector(ob$gr(p))
      held <- opal:::.opal_kkt_held(p, g, fit$bounds$lower, fit$bounds$upper)
      if (!any(held)) { cat(case, n, "none at bounds\n"); next }
      H <- ob$he(p); pd <- opal:::.opal_hessian_pd(H[!held, !held])$positive
      cat(case, n, "held:", nm(p)[held], "| grad", signif(g[held], 2), "| free PD", pd, "| full PD", opal:::.opal_hessian_pd(H)$positive, "\n")
      if (pd) { rr <- (se(H)[!held]) / se(H[!held, !held]); names(rr) <- nm(p)[!held]
        cat(sprintf("   median %.2f max %.2f (%s) >1.5x %d of %d", median(rr, na.rm=TRUE), max(rr, na.rm=TRUE), names(which.max(rr)), sum(rr > 1.5, na.rm=TRUE), length(rr)),
            "| B0", round(rr[grep("log_B0", names(rr))], 3), "| q", round(rr[grep("cpue_q", names(rr))], 3), "\n") }
    }, error = function(e) cat(case, n, conditionMessage(e), "\n"))
  }
}
