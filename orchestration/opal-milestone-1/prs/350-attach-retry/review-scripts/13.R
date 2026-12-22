lib <- commandArgs(TRUE)[1]; library(opal, lib.loc = lib)
for (h in list.files("/home/user/opal/tests/testthat", "^helper-(opal-fit|opal-object|opaka|synthetic|skip)\\.R$", full.names=TRUE)) source(h)
x <- small_opal_object(TRUE)
for (mx in 1:3) { t0 <- proc.time()[[3]]
  y <- opal_update(x, makeadfun_args = list(inner.control = list(maxit = mx)))
  r <- tryCatch(suppressWarnings(withCallingHandlers(opal_fit(y, check = FALSE), message = function(m) {cat(" [retry msg]"); invokeRestart("muffleMessage")})), error = function(e) e)
  cat(" maxit", mx, if (inherits(r, "error")) paste("ERROR:", substr(conditionMessage(r), 1, 70)) else paste("ok", r$fit$opt$objective), sprintf("(%.1f s)\n", proc.time()[[3]] - t0)) }
inputs <- opaka_inputs(); p <- inputs$parameters; p$rdev_y[] <- 0; m <- inputs$map; m$log_sigma_r <- NULL
t0 <- proc.time()[[3]]
y <- opal_obj(inputs$data, p, m, random = "rdev_y", makeadfun_args = list(inner.control = list(maxit = 2L)))
r <- tryCatch(suppressWarnings(withCallingHandlers(opal_fit(y, check = FALSE), message = function(m) {cat(" [retry msg]"); invokeRestart("muffleMessage")})), error = function(e) e)
cat(" opaka_inputs sigma_r fixed, maxit 2:", if (inherits(r, "error")) paste("ERROR:", substr(conditionMessage(r), 1, 70)) else paste("ok", r$fit$opt$objective), sprintf("(%.1f s)\n", proc.time()[[3]] - t0))
