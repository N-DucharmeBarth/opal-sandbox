# Point 5 measurements (#388). Run: Rscript --no-init-file <script>.R <this folder> [case]; needs the fork in /home/user/opal.
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
nm <- function(p) opal:::.opal_expand_parameter_names(names(p))
# What opal_estimates() sees at fit$fit$opt$par, and opal_check()'s verdict there.
state <- function(fit) {
  t0 <- proc.time()[3]
  s <- tryCatch(q(opal:::.opal_estimates_sdreport(fit)), error = function(e) e)
  chk <- q(opal_check(fit))$validation$fit$metrics
  par <- fit$fit$opt$par
  if (inherits(s, "error")) return(list(err = conditionMessage(s), chk = chk, par = par))
  se <- stats::setNames(q(summary(s, "fixed"))[, "Std. Error"], nm(par))
  re <- if (length(fit$random)) sqrt(s$diag.cov.random)
  list(pdHess = s$pdHess, se = se, re = re, chk = chk, par = par,
       s = s, secs = unname(proc.time()[3] - t0))
}
row <- function(label, z, ref) {
  if (!is.null(z$err)) return(data.frame(case = label, pdHess = NA, check_pd = z$chk$positive_hessian %||% NA,
    bounds = NROW(z$chk$at_bounds), grad = z$chk$max_gradient %||% NA, finite = "sdreport error", ratio = "", re = ""))
  ratio <- function(a, b) {
    r <- a / b; r <- r[is.finite(r)]
    if (!length(r)) return("-")
    sprintf("%.2f (%.2f-%.2f); %d%% >1.5x off", median(r), min(r), max(r),
            round(100 * mean(r > 1.5 | r < 1/1.5)))
  }
  data.frame(case = label, pdHess = z$pdHess, check_pd = z$chk$positive_hessian %||% NA,
    bounds = NROW(z$chk$at_bounds), grad = signif(z$chk$max_gradient %||% NA, 2),
    finite = sprintf("%d/%d", sum(is.finite(z$se)), length(z$se)),
    ratio = if (!is.null(ref)) ratio(z$se, ref$se[names(z$se)]) else "",
    re = if (length(z$re)) sprintf("%d/%d %s", sum(is.finite(z$re)), length(z$re),
      if (!is.null(ref$re)) ratio(z$re, ref$re) else "") else "")
}
# A point off the fitted one: each estimate plus sd * N(0,1), inside the bounds.
off <- function(fit, sd, seed = 1L) {
  set.seed(seed)
  par <- fit$fit$opt$par
  par[] <- pmin(pmax(par + sd * rnorm(length(par)), fit$bounds$lower), fit$bounds$upper)
  opt <- fit$fit$opt; opt$par <- par
  opt$objective <- as.numeric(q(opal_rtmb(fit))$fn(par))
  q(opal_attach_fit(fit, opt, check = FALSE))
}
