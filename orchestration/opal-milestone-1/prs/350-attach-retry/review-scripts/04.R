library(opal, lib.loc = "/tmp/lib-pr"); library(testthat)
for (h in list.files("/home/user/opal/tests/testthat", "^helper-(opal-fit|opal-object|opaka|synthetic|skip)\\.R$", full.names=TRUE)) source(h)
ns <- asNamespace("opal")
orig <- get("opal_fit", ns); state <- new.env(); state$armed <- FALSE; state$n <- 0L
wrap <- function(...) { a <- list(...)
  if (!is.null(a$obj) && state$armed) { state$armed <- FALSE; state$n <- state$n + 1L; stop("forced attach failure") }
  orig(...) }
unlockBinding("opal_fit", ns); assign("opal_fit", wrap, ns)
run <- function(label, expr) {
  state$n <- 0L; msgs <- character()
  r <- tryCatch(withCallingHandlers(expr, message = function(m) {msgs <<- c(msgs, conditionMessage(m)); invokeRestart("muffleMessage")},
     warning = function(w) invokeRestart("muffleWarning")), error = function(e) e)
  cat(sprintf("[%s] forced=%d result=%s retry_msgs=%d\n", label, state$n,
      if (inherits(r, "error")) paste("ERROR:", conditionMessage(r)) else class(r)[1], sum(grepl("retrying", msgs))))
  invisible(r)
}
x0 <- small_opal_object()
cat("random:", x0$random, "\n")
m <- x0$map; m$rdev_y <- NULL
xr <- opal_update(x0, map = m, random = "rdev_y")
cat("rdev mapped levels:", length(m$rdev_y), "\n")
plain <- run("RE plain", opal_fit(xr, check = FALSE))
state$armed <- TRUE; ret <- run("RE forced", opal_fit(xr, check = FALSE))
cat("  opt identical:", identical(plain$fit$opt$par, ret$fit$opt$par),
    " max dlpb:", max(abs(plain$fit$last_par_best - ret$fit$last_par_best)), "\n")
cat("  diagnostics record names:", names(ret$fit$diagnostics$optimisation), "\n")
cat("  identical diagnostics (minus elapsed):", identical(within(plain$fit$diagnostics$optimisation, rm(elapsed)), within(ret$fit$diagnostics$optimisation, rm(elapsed))), "\n")
# public attach never retries
state$armed <- TRUE; run("public opal_attach_fit forced", opal_attach_fit(xr, plain$fit$opt, check = FALSE))
# fixed effects untouched
xf <- opal_update(x0, random = character())
state$armed <- TRUE; run("FE forced", opal_fit(xf, check = FALSE))
# phases
b <- opal_build(xr)
ph <- opal_phases(b, rdev_y = 2)
xp <- opal_update(b, phases = ph)
state$armed <- TRUE; pr <- run("RE phases forced", opal_fit(xp, check = FALSE))
# refit from a fitted object with start
state$armed <- TRUE; rr <- run("RE refit start forced", opal_fit(ret, start = ret$fit$opt$par, check = FALSE))
# update control then refit
state$armed <- TRUE; ru <- run("RE opal_update(control) refit forced", opal_fit(opal_update(ret, control = list(eval.max = 500L)), check = FALSE))
# multistart: arm for first start only
starts <- opal_jitter(b, n = 2, seed = 1)
state$armed <- TRUE; ms <- run("multistart forced", opal_multistart(b, starts, check = FALSE))
print(ms$table[, intersect(names(ms$table), c("start","status","objective","warnings","error"))])
# check on retried fit; save/read round trip with empty cache
state$armed <- FALSE
ck <- run("opal_check retried", opal_check(ret)); print(ck$validation$fit$status)
f <- tempfile(fileext = ".rds"); opal_save(ret, f); opal_clear_cache()
rd <- run("opal_read retried", opal_read(f))
cat("  read lpb identical:", identical(rd$fit$last_par_best, ret$fit$last_par_best), "\n")
# reattach publicly a retried fit
run("public reattach of retried fit", opal_attach_fit(rd, rd$fit$opt, check = FALSE))
saveRDS(list(plain = plain, ret = ret), "/tmp/rv/small-fits.rds")
