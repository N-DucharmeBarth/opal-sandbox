# #388 at 0.01: random-effects fits stopped early, then continued as the message
# advises. "plain" is opakapaka with rdev_y random; "weak" also estimates the
# initial F of fishery 1 (standard error about 2).
suppressMessages(pkgload::load_all("/home/user/opal", quiet = TRUE))
q <- function(x) suppressWarnings(suppressMessages(x))
i <- opaka_quickstart_inputs()
build <- function(weak) {
  j <- i
  if (weak) {
    j$map$log_init_F_f <- factor(c(1, rep(NA, length(j$parameters$log_init_F_f) - 1)))
    j$parameters$log_init_F_f[1] <- -4
  }
  q(opal_build(opal_obj(j$data, j$parameters, map = j$map, random = "rdev_y")))
}
line <- function(label, x) {
  said <- "-"
  e <- withCallingHandlers(suppressWarnings(opal_estimates(x)), message = function(m) {
    said <<- sub("^opal_", "", class(m)[1]); invokeRestart("muffleMessage") })
  o <- q(opal_rtmb(x, fresh = TRUE)); p <- x$fit$opt$par
  H <- as.matrix(.opal_fit_hessian(o, p)); g <- as.vector(o$gr(p))
  d <- tryCatch(max(abs(solve(H, g)) / sqrt(diag(solve(H)))), error = function(err) NA)
  k <- e$effect == "fixed"
  cat(sprintf("%-32s dist %8.2g | finite se %3d of %3d | largest fixed se %s | %s\n", label, d,
              sum(is.finite(e$se)), nrow(e),
              if (any(is.finite(e$se[k]))) format(max(e$se[k], na.rm = TRUE), digits = 3) else "-",
              said)); flush(stdout())
}
for (weak in c(FALSE, TRUE)) {
  obj <- build(weak); name <- if (weak) "weak" else "plain"
  line(paste(name, "default"), q(opal_fit(obj, check = FALSE)))
  for (it in c(20, 30, 40)) {
    early <- q(opal_fit(obj, check = FALSE, control = list(iter.max = it, eval.max = 2 * it)))
    line(sprintf("%s stopped at %d", name, it), early)
    line("  advice as printed", q(opal_fit(early, newton_steps = 5,
         control = list(iter.max = 1000, eval.max = 2000), check = FALSE)))
  }
}
