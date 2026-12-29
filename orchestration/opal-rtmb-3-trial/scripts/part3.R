a <- commandArgs(TRUE); v <- a[1]; n <- a[2]
S <- "/tmp/claude-0/s/324038769730/scratchpad"
suppressMessages({library(opal); library(RTMB)})
stopifnot(format(packageVersion("RTMB")) == c(old="2.0", new="3.0")[[n]],
          format(packageVersion("TMB")) == c(old="1.9.25", new="1.9.27")[[n]])
out <- list()
quiet <- function(x) suppressMessages(x)
rec <- function(key, expr) {
  w <- character(); m <- character()
  val <- withCallingHandlers(tryCatch(expr, error = function(e) list(error = conditionMessage(e))),
    warning = function(e) { w <<- c(w, conditionMessage(e)); invokeRestart("muffleWarning") },
    message = function(e) { m <<- c(m, conditionMessage(e)); invokeRestart("muffleMessage") })
  out[[key]] <<- list(val = val, warnings = w, messages = m)
  cat(v, n, key, if (is.list(val) && !is.null(val$error)) paste("ERROR", val$error) else "ok", "nwarn", length(w), "\n")
  val
}
osa_tab <- function(x) as.data.frame(opal_derived(opal_osa(x), "osa")$residuals)
for (fam in c("multinomial", "Dirichlet", "Dirichlet-multinomial")) {
  inp <- opal_example_inputs(fam)
  for (re in c(FALSE, TRUE)) {
    key <- paste(fam, if (re) "re" else "fe")
    p <- inp$parameters; map <- inp$map
    if (re) map$rdev_y <- NULL
    fit <- NULL
    rec(paste(key, "fit"), {
      x <- opal_obj(inp$data, p, map = map, random = if (re) "rdev_y" else character(), bounds = inp$bounds)
      fit <- opal_fit(x)
      list(par = fit$fit$opt$par, objective = fit$fit$opt$objective, conv = fit$fit$opt$convergence)
    })
    if (is.null(fit)) next
    rec(paste(key, "osa"), osa_tab(fit))
    rec(paste(key, "sdr"), { o <- opal_rtmb(fit); o$fn(fit$fit$opt$par); s <- sdreport(o)
      list(sd = sqrt(diag(s$cov.fixed)), re = s$par.random, value = s$value, sdv = s$sd) })
    rec(paste(key, "simulate"), { o <- opal_rtmb(fit); o$fn(fit$fit$opt$par); set.seed(42); o$simulate() })
  }
}
# Opakapaka with random recruitment deviations
inp <- opaka_quickstart_inputs()
map <- inp$map
fit <- NULL
rec("opaka re fit", {
  map$rdev_y <- factor(seq_along(inp$parameters$rdev_y))
  x <- opal_obj(inp$data, inp$parameters, map = map, random = "rdev_y")
  fit <- opal_fit(x)
  list(par = fit$fit$opt$par, objective = fit$fit$opt$objective, conv = fit$fit$opt$convergence)
})
if (!is.null(fit)) {
  rec("opaka re osa", osa_tab(fit))
  rec("opaka re sdr", { o <- opal_rtmb(fit); o$fn(fit$fit$opt$par); s <- sdreport(o)
    list(sd = sqrt(diag(s$cov.fixed)), re = s$par.random, value = s$value, sdv = s$sd) })
  rec("opaka re simulate", { o <- opal_rtmb(fit); o$fn(fit$fit$opt$par); set.seed(42); o$simulate() })
}
fit <- NULL
rec("opaka fe fit", { fit <- opal_fit(opal_obj(inp$data, inp$parameters, map = inp$map))
  list(par = fit$fit$opt$par, objective = fit$fit$opt$objective, conv = fit$fit$opt$convergence) })
rec("opaka fe osa", osa_tab(fit))
rec("opaka fe mcmc", {
  mc <- opal_mcmc(fit, num_samples = 200, num_warmup = 200, chains = 1, cores = 1, seed = 11, refresh = 0)
  s <- mc$mcmc; list(str = names(s), samples = s$samples, sp = s$sampler_params)
})
saveRDS(out, file.path(S, sprintf("p3-%s-%s.rds", v, n)))
