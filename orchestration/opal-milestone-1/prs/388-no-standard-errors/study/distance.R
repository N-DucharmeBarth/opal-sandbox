# Q1 of #388: how far from the optimum are standard errors still right?
# Run: Rscript --no-init-file distance.R <out folder> <model>; needs the fork in /home/user/opal.
# "dist" is opal's own measure (.opal_estimates_distance()), "true" the largest
# |estimate - optimum| / (standard error at the optimum), "se" the range of the
# standard errors over those at the optimum (parameters not held there).
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
a <- commandArgs(TRUE); out <- a[1]; m <- a[2]
cases <- "/home/user/opal-sandbox/case-studies"
# A point `p` of the fit `x`: distance, held parameters and standard errors.
at <- function(x, obj, p) {
  g <- as.vector(obj$gr(p)); H <- as.matrix(.opal_fit_hessian(obj, p))
  held <- .opal_kkt_held(p, g, x$bounds$lower, x$bounds$upper)
  f <- !held
  pd <- isTRUE(tryCatch(.opal_hessian_pd(H[f, f, drop = FALSE])$positive, error = function(e) FALSE))
  se <- rep(NA_real_, length(p))
  if (pd) se[f] <- suppressWarnings(sqrt(diag(solve(H[f, f, drop = FALSE]))))
  report <- structure(list(gradient.fixed = g), opal_hessian = H)
  d <- if (pd) .opal_estimates_distance(list(fit = list(opt = list(par = p)), bounds = x$bounds),
                                        report)$distance else NA_real_
  list(p = p, se = se, held = sum(held), pd = pd, dist = d, grad = max(abs(g[f])))
}
show <- function(label, z, ref) {
  k <- ref$free
  r <- z$se[k] / ref$se[k]; r <- r[is.finite(r)]
  cat(sprintf("%-14s %-22s grad %8.2g | %s | held %d | dist %8.2g | true %8.2g | se %s\n",
    m, label, z$grad, if (z$pd) "PD    " else "not PD", z$held, z$dist,
    max(abs(z$p - ref$p)[k] / ref$se[k]),
    if (length(r)) sprintf("%.3g-%.3g (%d%% >1.1x off)", min(r), max(r),
                           round(100 * mean(r > 1.1 | r < 1 / 1.1))) else "-"))
  flush(stdout())
}
study <- function(x, label = "") {
  x <- if (is.null(x$build)) q(opal_build(x)) else x
  obj <- q(opal_rtmb(x, fresh = TRUE))
  lower <- x$bounds$lower; upper <- x$bounds$upper
  start <- q(opal_rtmb(opal_build(opal_obj(x$data, x$parameters, map = x$map,
                                          random = as.character(x$random))))$par)
  run <- function(p, k) q(stats::nlminb(p, obj$fn, obj$gr, lower = lower, upper = upper,
                                        control = list(iter.max = k, eval.max = 2 * k)))$par
  default <- if (is.null(x$fit$opt)) run(start, 10000L) else x$fit$opt$par
  # The reference: Newton steps from the default (or stored) point.
  best <- default
  for (i in 1:5) {
    g <- as.vector(obj$gr(best)); H <- as.matrix(.opal_fit_hessian(obj, best))
    f <- !.opal_kkt_held(best, g, lower, upper)
    if (max(abs(g[f])) < 1e-7) break
    step <- tryCatch(solve(H[f, f], g[f]), error = function(e) NULL)
    if (is.null(step)) break
    new <- best; new[f] <- pmin(pmax(best[f] - step, lower[f]), upper[f])
    if (!isTRUE(obj$fn(new) <= obj$fn(best) + 1e-6)) break
    best <- new
  }
  ref <- at(x, obj, best)
  ref$free <- is.finite(ref$se)
  show(paste(label, "optimum"), ref, ref)
  if (!ref$pd) return(invisible())
  show(paste(label, "default/stored"), at(x, obj, default), ref)
  for (f in c(0.03, 0.1, 0.3, 1)) {
    set.seed(1)
    p <- best; k <- ref$free
    p[k] <- pmin(pmax(best[k] + f * ref$se[k] * rnorm(sum(k)), lower[k]), upper[k])
    show(sprintf("%s off %g se", label, f), at(x, obj, p), ref)
  }
  for (k in c(10, 20, 40, 80, 150, 300)) {
    p <- tryCatch(run(start, k), error = function(e) NULL)
    if (!is.null(p)) show(sprintf("%s nlminb %d", label, k), at(x, obj, p), ref)
  }
}
get <- function(n) { e <- new.env(); utils::data(list = n, package = "opal", envir = e); e[[n]] }
ext <- function(f) q(opal_read(system.file("extdata", f, package = "opal")))
stored <- function(case, file = paste0(case, "-opal-fits.rds")) {
  readRDS(file.path(cases, case, "vignettes/data", file))
}
i <- if (grepl("^opaka", m)) opaka_quickstart_inputs()
switch(m,
  opaka = study(q(opal_obj(i$data, i$parameters, map = i$map))),
  `opaka-random` = study(q(opal_obj(i$data, i$parameters, map = i$map, random = "rdev_y"))),
  example = study(ext("assessment_example.rds")),
  `io-yft-age` = study(ext("io_yft_age_sf_fit.rds")),
  baseline = study(q(opal_obj(get("opal_baseline_data"), get("opal_baseline_parameters"),
                              get("opal_baseline_map"), bounds = get("opal_baseline_bounds")))),
  stored = {
    # Every stored fit, where it is: distance only.
    files <- list.files(cases, "fit.*\\.rds$", recursive = TRUE, full.names = TRUE)
    files <- c(files, system.file("extdata", c("opaka_quickstart_fit.rds",
      "assessment_example.rds", "io_yft_age_sf_fit.rds"), package = "opal"))
    one <- function(label, x) {
      r <- tryCatch({
        obj <- q(opal_rtmb(x, fresh = TRUE)); z <- at(x, obj, x$fit$opt$par)
        sprintf("grad %8.2g | %s | held %d | dist %8.2g | %d par", z$grad,
                if (z$pd) "PD    " else "not PD", z$held, z$dist, length(z$p))
      }, error = function(e) paste("error:", substr(conditionMessage(e), 1, 90)))
      cat(sprintf("%-45s %s\n", label, r)); flush(stdout())
    }
    walk <- function(x, label) {
      if (inherits(x, "opal_obj")) one(label, x) else if (is.list(x) && !is.data.frame(x)) {
        for (n in names(x)) walk(x[[n]], paste(label, n))
      }
    }
    for (f in files) {
      o <- tryCatch(q(if (grepl("extdata", f)) opal_read(f) else readRDS(f)), error = function(e) NULL)
      walk(o, sub(".rds", "", basename(f)))
    }
  },
  { p <- strsplit(m, ":")[[1]]; study(stored(p[1])[[p[2]]]) })
