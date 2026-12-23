# #274 emulation: perturbed fixed starts of the phased-estimation `random` case.
# For each start: default inner settings; on failure, classify TMB's error and
# try candidate robust inner settings from the same (configured) inner start.
# Usage: Rscript emulate.R <n> <eps> <seed>
suppressPackageStartupMessages(library(opal))
a <- commandArgs(TRUE); n <- as.integer(a[1]); eps <- as.numeric(a[2]); seed <- as.integer(a[3])
inputs <- opaka_quickstart_inputs(); map <- inputs$map; parameters <- inputs$parameters
map$log_sigma_r <- NULL; parameters$rdev_y[] <- 0
x <- opal_obj(inputs$data, parameters, map, random = "rdev_y")
data <- opal:::.opal_runtime_data(x$data, x$map, x$parameters)
obj <- RTMB::MakeADFun(opal:::cmb(opal:::opal_model, data), x$parameters, map = x$map,
                       random = x$random, silent = TRUE)
env <- obj$env; p0 <- env$par; ic0 <- env$inner.control
cands <- list(
  default = list(),
  tol10_0 = list(tol10 = 0),
  ustep_small = list(ustep = 1e-3),
  power_slow = list(power = 0.9),
  maxit_tol10 = list(maxit = 5000, tol10 = 0),
  combo = list(tol10 = 0, power = 0.9)
)
eval_with <- function(pp, extra) {
  env$inner.control <- modifyList(ic0, extra)
  env$last.par.best <- p0; env$last.par <- p0; env$value.best <- Inf
  try(stop("marker"), silent = TRUE)
  t0 <- proc.time()[[3]]
  v <- obj$fn(pp)
  err <- if (!is.finite(v)) sub("^Error.*? : ", "", trimws(geterrmessage())) else ""
  g <- if (is.finite(v)) obj$gr(pp) else NA
  list(v = v, gok = all(is.finite(g)), err = err, t = proc.time()[[3]] - t0)
}
set.seed(seed)
rows <- list()
for (i in seq_len(n)) {
  pp <- obj$par * (1 + eps * rnorm(length(obj$par))) + eps * rnorm(length(obj$par))
  d <- eval_with(pp, list())
  r <- data.frame(i = i, cand = "default", v = d$v, gok = d$gok, err = d$err, t = d$t)
  if (!is.finite(d$v) || !d$gok) {
    for (nm in names(cands)[-1]) {
      e <- eval_with(pp, cands[[nm]])
      r <- rbind(r, data.frame(i = i, cand = nm, v = e$v, gok = e$gok, err = e$err, t = e$t))
    }
  }
  rows[[i]] <- r
}
res <- do.call(rbind, rows)
saveRDS(res, sprintf("emulate-%g-%d.rds", eps, seed))
cat("eps", eps, "seed", seed, "n", n, "\n")
fails <- unique(res$i[res$cand == "default" & (!is.finite(res$v) | !res$gok)])
cat("default failures:", length(fails), "\n")
print(table(res$err[res$cand == "default" & res$i %in% fails]))
f <- res[res$i %in% fails, ]
print(aggregate(cbind(ok = is.finite(v) & gok, t) ~ cand, data = f, FUN = mean))
print(f[, c("i", "cand", "v", "gok", "err", "t")])
