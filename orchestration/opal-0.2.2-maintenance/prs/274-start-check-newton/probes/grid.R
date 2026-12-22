# #274: look for starts where TMB's inner Newton stops with "Too many failed attempts".
suppressPackageStartupMessages(library(opal))
inputs <- opaka_quickstart_inputs(); map <- inputs$map; parameters <- inputs$parameters
map$log_sigma_r <- NULL; parameters$rdev_y[] <- 0
x <- opal_obj(inputs$data, parameters, map, random = "rdev_y")
data <- opal:::.opal_runtime_data(x$data, x$map, x$parameters)
obj <- RTMB::MakeADFun(opal:::cmb(opal:::opal_model, data), x$parameters, map = x$map,
                       random = x$random, silent = TRUE)
env <- obj$env; p0 <- env$par; ic0 <- env$inner.control
cat("fixed:", names(obj$par), "\n")
one <- function(par, ic = list()) {
  env$inner.control <- modifyList(ic0, ic)
  env$last.par.best <- p0; env$last.par <- p0; env$value.best <- Inf
  try(stop("marker"), silent = TRUE)
  v <- obj$fn(par)
  if (is.finite(v)) "" else substr(trimws(sub("^Error.*? : ", "", geterrmessage())), 1, 50)
}
res <- list()
for (j in seq_along(obj$par)) for (d in c(-3, -2, -1, -0.5, 0.5, 1, 2, 3)) {
  par <- obj$par; par[j] <- par[j] + d
  e <- one(par)
  res[[length(res) + 1]] <- data.frame(j = j, name = names(obj$par)[j], d = d, err = e)
  if (grepl("Too many", e)) {
    alt <- sapply(list(tol10_0 = list(tol10 = 0), tol10_0_maxit = list(tol10 = 0, maxit = 5000),
                       power9 = list(power = 0.9), ustep = list(ustep = 1e-3)),
                  function(ic) one(par, ic))
    cat("TOO MANY at", names(obj$par)[j], d, "->", paste(names(alt), alt, sep = "=", collapse = " | "), "\n")
  }
}
res <- do.call(rbind, res)
print(table(res$err))
print(res[res$err != "", ])
