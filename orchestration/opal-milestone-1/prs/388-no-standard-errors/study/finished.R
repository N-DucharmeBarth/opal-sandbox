# Q1 of #388, the other side: which fits a user would call finished would lose
# their standard errors at a threshold of 0.01, 0.03 or 0.1?
# Run: Rscript --no-init-file finished.R <out folder> <random|stored>
# "worst passing" is the largest distance any point with |gradient| <= tol can
# have at this Hessian: max_i tol * sum_j |V[i, j]| / se_i, V = solve(H).
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
m <- commandArgs(TRUE)[2]
cases <- "/home/user/opal-sandbox/case-studies"
report <- function(label, x) {
  r <- tryCatch({
    obj <- q(opal_rtmb(x, fresh = TRUE)); p <- x$fit$opt$par
    g <- as.vector(obj$gr(p)); H <- as.matrix(.opal_fit_hessian(obj, p))
    f <- !.opal_kkt_held(p, g, x$bounds$lower, x$bounds$upper)
    chk <- q(opal_check(x))$validation$fit
    if (!isTRUE(.opal_hessian_pd(H[f, f, drop = FALSE])$positive)) {
      sprintf("grad %8.2g | passes %-5s | not PD (no se at any threshold)", max(abs(g[f])), chk$passes)
    } else {
      V <- solve(H[f, f, drop = FALSE]); se <- sqrt(diag(V))
      worst <- function(tol) max(tol * rowSums(abs(V)) / se)
      sprintf(paste("grad %8.2g | passes %-5s | dist %8.2g | largest se %7.2g |",
                    "worst at |g| 1e-3 %7.2g, at 1e-2 %7.2g"), max(abs(g[f])), chk$passes,
              max(abs(V %*% g[f]) / se), max(se), worst(1e-3), worst(1e-2))
    }
  }, error = function(e) paste("error:", substr(conditionMessage(e), 1, 90)))
  cat(sprintf("%-40s %s\n", label, r)); flush(stdout())
}
if (m == "stored") {
  files <- c(list.files(cases, "fit.*\\.rds$", recursive = TRUE, full.names = TRUE),
             system.file("extdata", c("opaka_quickstart_fit.rds", "assessment_example.rds",
                                      "io_yft_age_sf_fit.rds"), package = "opal"))
  walk <- function(x, label) {
    if (inherits(x, "opal_obj")) report(label, x) else if (is.list(x) && !is.data.frame(x)) {
      for (n in names(x)) walk(x[[n]], paste(label, n))
    }
  }
  for (f in files) {
    o <- tryCatch(q(if (grepl("extdata", f)) opal_read(f) else readRDS(f)), error = function(e) NULL)
    walk(o, sub(".rds", "", basename(f)))
  }
} else {
  i <- opaka_quickstart_inputs()
  small <- function(random) q(opal_build(opal_obj(i$data, i$parameters, map = i$map, random = random)))
  obj <- small("rdev_y")
  report("opaka random, default", q(opal_fit(obj)))
  start <- q(opal_rtmb(obj, fresh = TRUE))$par
  for (seed in 1:4) {
    set.seed(seed)
    s <- start; s[] <- pmin(pmax(start + 0.1 * rnorm(length(start)), obj$bounds$lower), obj$bounds$upper)
    report(sprintf("opaka random, default, start %d", seed), q(opal_fit(obj, start = s)))
  }
  report("opaka random, newton_steps 3", q(opal_fit(obj, newton_steps = 3L)))
  report("opaka fixed, default", q(opal_fit(small(character()))))
  # Passing fits with a gradient just under the limit: the optimum pushed off
  # in random directions until the largest gradient is 0.9e-3.
  for (random in list("rdev_y", character())) {
    obj <- small(random)
    best <- q(opal_fit(obj, newton_steps = 5L))
    o <- q(opal_rtmb(best, fresh = TRUE))
    for (seed in 1:5) {
      set.seed(seed)
      z <- rnorm(length(best$fit$opt$par))
      p <- best$fit$opt$par
      s <- 1e-6 / max(abs(o$gr(p + 1e-6 * z) - o$gr(p))) * 0.9e-3
      p[] <- p + s * z
      opt <- best$fit$opt; opt$par <- p; opt$objective <- as.numeric(o$fn(p))
      report(sprintf("opaka %s, gradient 0.9e-3, seed %d",
                     if (length(random)) "random" else "fixed", seed),
             q(opal_attach_fit(best, opt, check = FALSE)))
    }
  }
}
